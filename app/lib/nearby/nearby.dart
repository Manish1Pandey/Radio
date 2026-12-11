import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_pcm_sound/flutter_pcm_sound.dart';
import 'package:nsd/nsd.dart';
import 'package:record/record.dart';

import 'background.dart';

const _serviceType = '_radiocast._tcp';
const _sampleRate = 16000;
const _magic = [0x52, 0x43, 0x53, 0x54]; // "RCST"

class NearbyException implements Exception {
  const NearbyException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// A live broadcast found on the local network.
class Channel {
  const Channel({
    required this.number,
    required this.name,
    required this.host,
    required this.port,
    required this.id,
  });

  final int number;
  final String name;
  final InternetAddress host;
  final int port;
  final String id; // the broadcasting phone, so a phone never lists itself

  String get key => '$id:$number';
}

/// Broadcasting and listening over the local Wi-Fi or hotspot, with no internet.
///
/// A broadcaster runs a small TCP server and announces it on the network. Each
/// listener connects, receives a six-byte header ("RCST", version, sample rate in
/// kHz) and then raw 16-bit mono audio.
class Nearby extends ChangeNotifier {
  final _id = Random.secure().nextInt(1 << 32).toRadixString(16);

  /// Called before this starts to play, so FM and online radio can stop.
  VoidCallback? onStart;

  String? error;

  // Finding
  Discovery? _discovery;
  final _found = <String, Channel>{};
  bool finding = false;

  List<Channel> get channels =>
      _found.values.toList()..sort((a, b) => a.number.compareTo(b.number));

  // Broadcasting
  final _recorder = AudioRecorder();
  ServerSocket? _server;
  Registration? _registration;
  StreamSubscription<Uint8List>? _mic;
  final _clients = <Socket, bool>{}; // socket -> still sending the last chunk
  int? liveChannel;
  double level = 0;
  DateTime _lastMeter = DateTime.fromMillisecondsSinceEpoch(0);

  bool get live => liveChannel != null;
  int get listeners => _clients.length;

  // Listening
  Socket? _link;
  Channel? tuned;
  bool _prefilled = false;
  final _queue = <Uint8List>[];
  int _queued = 0;

  bool get listening => tuned != null;

  Future<void> startFinding() async {
    if (finding) return;
    finding = true;
    error = null;
    notifyListeners();
    try {
      final discovery = await startDiscovery(
        _serviceType,
        autoResolve: true,
        ipLookupType: IpLookupType.v4,
      );
      _discovery = discovery;
      discovery.addServiceListener((service, status) {
        if (status == ServiceStatus.found) {
          _add(service);
        } else {
          _found.removeWhere(
            (key, channel) =>
                channel.port == service.port &&
                channel.number.toString() == _text(service, 'channel') &&
                channel.id == _text(service, 'id'),
          );
        }
        notifyListeners();
      });
      for (final service in discovery.services) {
        _add(service);
      }
    } catch (_) {
      finding = false;
      error = 'Cannot look for broadcasts. Join the same Wi-Fi or hotspot.';
    }
    notifyListeners();
  }

  String? _text(Service service, String key) {
    final value = service.txt?[key];
    return value == null ? null : utf8.decode(value);
  }

  void _add(Service service) {
    final id = _text(service, 'id');
    final number = int.tryParse(_text(service, 'channel') ?? '');
    final address = service.addresses
        ?.where((a) => a.type == InternetAddressType.IPv4)
        .firstOrNull;
    if (id == null || id == _id || number == null || address == null) return;
    final channel = Channel(
      number: number,
      name: _text(service, 'name') ?? '',
      host: address,
      port: service.port ?? 0,
      id: id,
    );
    _found[channel.key] = channel;
  }

  /// Looks again, for when the Wi-Fi changed or the first search failed.
  Future<void> refresh() async {
    await stopFinding();
    await startFinding();
  }

  Future<void> stopFinding() async {
    final discovery = _discovery;
    _discovery = null;
    finding = false;
    _found.clear();
    if (discovery != null) await stopDiscovery(discovery);
    notifyListeners();
  }

  // ---- Broadcasting ----

  Future<void> broadcast({required int channel, required String name}) async {
    if (live) return;
    if (name.length > 30) name = name.substring(0, 30);
    error = null;
    onStart?.call();
    await stopListening();
    try {
      if (!await _recorder.hasPermission()) {
        throw const NearbyException('Allow the microphone to broadcast.');
      }
      final server = await ServerSocket.bind(InternetAddress.anyIPv4, 0);
      _server = server;
      server.listen(_accept);
      _registration = await register(
        Service(
          name: 'Radio $channel',
          type: _serviceType,
          port: server.port,
          txt: {
            'id': Uint8List.fromList(utf8.encode(_id)),
            'channel': Uint8List.fromList(utf8.encode('$channel')),
            'name': Uint8List.fromList(utf8.encode(name)),
          },
        ),
      );
      await Background.start(
        'Broadcasting on channel $channel',
        microphone: true,
      );
      final stream = await _recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: _sampleRate,
          numChannels: 1,
        ),
      );
      _mic = stream.listen(_onAudio);
      liveChannel = channel;
    } on NearbyException catch (failure) {
      error = failure.message;
      await stopBroadcast();
    } catch (e) {
      error = 'Could not start the broadcast.';
      await stopBroadcast();
    }
    notifyListeners();
  }

  void _accept(Socket client) {
    client.setOption(SocketOption.tcpNoDelay, true);
    client.add([..._magic, 1, _sampleRate ~/ 1000]);
    _clients[client] = false;
    void drop([Object? why]) {
      if (_clients.remove(client) != null) notifyListeners();
      client.destroy();
    }

    client.listen(
      (_) {},
      onDone: drop,
      onError: (e) => drop(e),
      cancelOnError: true,
    );
    notifyListeners();
  }

  void _onAudio(Uint8List chunk) {
    var sum = 0.0;
    final count = chunk.lengthInBytes ~/ 2;
    final view = ByteData.sublistView(chunk);
    for (var i = 0; i < count; i++) {
      final sample = view.getInt16(i * 2, Endian.little);
      sum += sample * sample;
    }
    final rms = count == 0 ? 0.0 : sqrt(sum / count) / 32768;
    level = (rms * 4).clamp(0.0, 1.0);
    final now = DateTime.now();
    final redraw =
        now.difference(_lastMeter) > const Duration(milliseconds: 100);
    if (redraw) _lastMeter = now;
    for (final client in _clients.keys.toList()) {
      // A slow listener skips audio instead of building up a delay.
      if (_clients[client] ?? false) continue;
      _clients[client] = true;
      client.add(chunk);
      client.flush().then((_) {
        if (_clients.containsKey(client)) _clients[client] = false;
      }, onError: (_) {});
    }
    if (redraw) notifyListeners();
  }

  Future<void> stopBroadcast() async {
    if (!live && _server == null && _mic == null && _registration == null) {
      return;
    }
    liveChannel = null;
    level = 0;
    await _mic?.cancel();
    _mic = null;
    if (await _recorder.isRecording()) await _recorder.stop();
    for (final client in _clients.keys.toList()) {
      client.destroy();
    }
    _clients.clear();
    await _server?.close();
    _server = null;
    final registration = _registration;
    _registration = null;
    if (registration != null) await unregister(registration);
    await Background.stop();
    notifyListeners();
  }

  // ---- Listening ----

  int _run = 0; // a newer tap or a stop makes older ones give up

  Future<void> listen(Channel channel) async {
    error = null;
    onStart?.call();
    await stopBroadcast();
    await stopListening();
    final run = ++_run;
    tuned = channel;
    notifyListeners();
    try {
      final link = await Socket.connect(
        channel.host,
        channel.port,
        timeout: const Duration(seconds: 8),
      );
      if (run != _run) {
        link.destroy();
        return;
      }
      link.setOption(SocketOption.tcpNoDelay, true);
      _link = link;
      await Background.start(
        'Listening to channel ${channel.number}',
        microphone: false,
      );
      if (run != _run) return;
      await FlutterPcmSound.setup(sampleRate: _sampleRate, channelCount: 1);
      if (run != _run) {
        await FlutterPcmSound.release();
        return;
      }
      await FlutterPcmSound.setFeedThreshold(_sampleRate ~/ 10);
      FlutterPcmSound.setFeedCallback(_feed);
      _prefilled = false;
      final header = BytesBuilder();
      var carry = -1;
      var gotHeader = false;
      link.listen(
        (data) {
          var bytes = data;
          if (!gotHeader) {
            header.add(data);
            if (header.length < 6) return;
            final all = header.takeBytes();
            if (!listEquals(all.sublist(0, 4), _magic)) {
              _lost('This is not a Radio broadcast.', run);
              return;
            }
            gotHeader = true;
            bytes = Uint8List.fromList(all.sublist(6));
          }
          if (carry >= 0) {
            bytes = Uint8List.fromList([carry, ...bytes]);
            carry = -1;
          }
          if (bytes.length.isOdd) {
            carry = bytes.last;
            bytes = Uint8List.sublistView(bytes, 0, bytes.length - 1);
          }
          if (bytes.isNotEmpty) _receive(bytes);
        },
        onDone: () => _lost('The broadcast ended.', run),
        onError: (_) => _lost('Lost the broadcast.', run),
        cancelOnError: true,
      );
    } catch (_) {
      if (run != _run) return;
      await _lost('Cannot reach this broadcast. Try again in a moment.', run);
      // The listing may be stale: forget it and search again.
      _found.remove(channel.key);
      if (finding) await refresh();
    }
  }

  void _receive(Uint8List bytes) {
    _queue.add(bytes);
    _queued += bytes.length;
    // More than a second behind: skip ahead to stay live.
    while (_queued > _sampleRate * 2 && _queue.length > 1) {
      _queued -= _queue.removeAt(0).length;
    }
    if (!_prefilled && _queued >= _sampleRate * 2 ~/ 5) {
      _prefilled = true;
      FlutterPcmSound.start();
    }
  }

  void _feed(int remainingFrames) {
    if (!listening) return;
    const want = _sampleRate ~/ 10 * 2; // bytes per 100 ms
    final out = BytesBuilder(copy: false);
    while (out.length < want && _queue.isNotEmpty) {
      final first = _queue.first;
      final take = min(want - out.length, first.length);
      out.add(Uint8List.sublistView(first, 0, take));
      _queued -= take;
      if (take == first.length) {
        _queue.removeAt(0);
      } else {
        _queue[0] = Uint8List.sublistView(first, take);
      }
    }
    final data = out.takeBytes();
    FlutterPcmSound.feed(
      PcmArrayInt16(
        bytes: data.isEmpty
            ? ByteData(_sampleRate ~/ 40 * 2) // a short gap of silence
            : data.buffer.asByteData(data.offsetInBytes, data.lengthInBytes),
      ),
    );
  }

  Future<void> _lost(String message, int run) async {
    if (run != _run) return; // that session was already replaced or stopped
    await stopListening();
    error = message;
    notifyListeners();
  }

  Future<void> stopListening() async {
    _run++;
    if (tuned == null && _link == null) return;
    tuned = null;
    final link = _link;
    _link = null;
    link?.destroy();
    _queue.clear();
    _queued = 0;
    FlutterPcmSound.setFeedCallback(null);
    await FlutterPcmSound.release();
    await Background.stop();
    notifyListeners();
  }

  Future<void> stopAll() async {
    await stopBroadcast();
    await stopListening();
  }
}
