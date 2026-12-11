import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import 'fm.dart';
import 'station.dart';
import 'store.dart';

enum PlayerStatus { idle, loading, playing, stopped }

/// The one player behind the screens and the notification. FM and internet
/// radio never play at the same time.
class RadioPlayer extends BaseAudioHandler with ChangeNotifier {
  RadioPlayer(this.store) {
    _fm.onExit = () {
      if (station?.isFm ?? false) _fail('FM stopped unexpectedly.');
    };
    for (final slot in _slots) {
      slot.player.playerStateStream.listen((state) {
        if (slot != _active || !_wanted) return;
        if (state.processingState == ProcessingState.completed) {
          _fail('The station ended the stream.');
        } else if (state.processingState == ProcessingState.ready &&
            state.playing) {
          _set(PlayerStatus.playing);
        } else {
          _set(PlayerStatus.loading);
        }
      });
      slot.player.errorStream.listen((_) {
        if (slot == _active) {
          _fail('This station is not responding.');
        } else {
          slot.station = null; // a neighbour failed; it reloads when needed
        }
      });
    }
    _listenToSystem();
  }

  final Store store;
  final _fm = Fm();
  // Three players: the station playing plus the ones either side of it in the
  // list, kept connected and silent so that stepping to them is instant.
  final _slots = List.generate(
    3,
    (_) => _Slot(AudioPlayer(
      // The app handles focus itself, so silent neighbours cannot pause each other.
      handleInterruptions: false,
      handleAudioSessionActivation: false,
      // Live radio: start after one second of audio instead of two and a half.
      audioLoadConfiguration: const AudioLoadConfiguration(
        androidLoadControl: AndroidLoadControl(
          minBufferDuration: Duration(seconds: 20),
          maxBufferDuration: Duration(seconds: 30),
          bufferForPlaybackDuration: Duration(seconds: 1),
          bufferForPlaybackAfterRebufferDuration: Duration(seconds: 2),
        ),
      ),
    )),
  );
  _Slot? _active;
  List<Station> _queue = const [];
  int _preloadRun = 0;

  Station? station;
  PlayerStatus status = PlayerStatus.idle;
  String? error;
  bool speaker = false;
  bool scanning = false;
  bool _wanted = false;
  int _request = 0;

  Future<void> _listenToSystem() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    // just_audio handles calls and unplugging itself; FM has to be told.
    session.interruptionEventStream.listen((event) {
      if (event.begin && (station?.isFm ?? false)) stop();
    });
    session.becomingNoisyEventStream.listen((_) {
      if (station?.isFm ?? false) stop();
    });
  }

  Future<void> playStation(Station next, {List<Station>? queue}) async {
    if (scanning) return;
    if (queue != null) _queue = [for (final item in queue) if (!item.isFm) item];
    final request = ++_request;
    station = next;
    error = null;
    _wanted = true;
    mediaItem.add(MediaItem(
      id: next.id,
      title: next.title,
      artist: next.isFm ? 'FM radio' : next.detail,
    ));
    // A ready neighbour starts at once, so there is nothing to announce.
    final ready = !next.isFm &&
        _slots.any((slot) =>
            slot.station?.id == next.id &&
            slot.player.processingState == ProcessingState.ready);
    if (ready) {
      notifyListeners();
    } else {
      _set(PlayerStatus.loading);
    }
    try {
      if (next.isFm) {
        await _stopWeb();
        await _startFm(next.khz!);
        if (request == _request) _set(PlayerStatus.playing);
      } else {
        await _fm.stop();
        await _playOnline(next, request);
      }
    } on FmException catch (failure) {
      if (request == _request) _fail(failure.message);
    } catch (_) {
      if (request == _request) _fail('This station is not responding.');
    }
  }

  Future<void> _playOnline(Station next, int request) async {
    final wanted = _neighbours(next).map((item) => item.id).toSet();
    var slot = _slots.where((item) => item.station?.id == next.id).firstOrNull;
    final loaded = slot != null;
    slot ??= _freeSlot(wanted, next.id);
    final previous = _active;
    if (previous != null && previous != slot) await previous.player.setVolume(0);
    _active = slot;
    if (!loaded) {
      slot.station = next;
      await slot.player.setVolume(0);
      await slot.player.setUrl(next.url!).timeout(const Duration(seconds: 20));
    }
    if (request != _request) return;
    await slot.player.setVolume(1);
    unawaited(slot.player.play());
    // A neighbour was already playing silently, so no state change will announce it.
    final state = slot.player.playerState;
    if (state.processingState == ProcessingState.ready && state.playing) {
      _set(PlayerStatus.playing);
    }
    unawaited(_preload());
  }

  /// The stations either side of [around] in the list it was chosen from.
  List<Station> _neighbours(Station around) {
    final at = _queue.indexWhere((item) => item.id == around.id);
    if (at < 0 || _queue.length < 2) return const [];
    final next = _queue[(at + 1) % _queue.length];
    final before = _queue[(at - 1 + _queue.length) % _queue.length];
    return before.id == next.id ? [next] : [next, before];
  }

  _Slot _freeSlot(Set<String> wanted, String keep) => _slots.firstWhere(
        (slot) =>
            slot != _active &&
            (slot.station == null ||
                (!wanted.contains(slot.station!.id) && slot.station!.id != keep)),
        orElse: () => _slots.firstWhere((slot) => slot != _active),
      );

  Future<bool> _onWifi() async {
    final links = await Connectivity().checkConnectivity();
    return links.contains(ConnectivityResult.wifi) ||
        links.contains(ConnectivityResult.ethernet);
  }

  /// Connects the neighbours silently. Wi-Fi only, because each one downloads audio.
  Future<void> _preload() async {
    final run = ++_preloadRun;
    final current = _active?.station;
    if (current == null || current.isFm) return;
    final wanted = await _onWifi() ? _neighbours(current) : const <Station>[];
    if (run != _preloadRun) return;
    for (final slot in _slots) {
      if (slot != _active && !wanted.any((item) => item.id == slot.station?.id)) {
        slot.station = null;
        await slot.player.stop();
      }
    }
    for (final item in wanted) {
      if (_slots.any((slot) => slot.station?.id == item.id)) continue;
      final slot = _slots.where((s) => s != _active && s.station == null).firstOrNull;
      if (slot == null) return;
      slot.station = item;
      try {
        await slot.player.setVolume(0);
        await slot.player.setUrl(item.url!).timeout(const Duration(seconds: 20));
        if (run != _preloadRun) return;
        unawaited(slot.player.play());
      } catch (_) {
        slot.station = null; // it will load normally when chosen
      }
    }
  }

  Future<void> _stopWeb() async {
    _preloadRun++;
    _active = null;
    for (final slot in _slots) {
      slot.station = null;
      await slot.player.stop();
    }
  }

  Future<void> _startFm(int khz) async {
    final session = await AudioSession.instance;
    if (!await session.setActive(true)) {
      throw const FmException('Another app is using audio.');
    }
    await _fm.start();
    await _fm.tune(khz);
    store.frequency = khz;
    await _fm.output(speaker: speaker);
  }

  Future<void> seekFm({required bool up}) async {
    if (scanning || !(station?.isFm ?? false) || !_fm.isOn) return;
    try {
      final khz = await _fm.seek(up: up);
      station = Station.fm(khz);
      store.frequency = khz;
      mediaItem.add(MediaItem(id: station!.id, title: station!.title));
      notifyListeners();
    } on FmException catch (failure) {
      _fail(failure.message);
    }
  }

  /// Sweeps the band once, silently, and remembers what was found.
  Future<void> scan() async {
    if (scanning) return;
    final resume = station?.isFm ?? false ? station!.khz! : store.frequency;
    await playStation(Station.fm(resume));
    if (status != PlayerStatus.playing) return;
    scanning = true;
    notifyListeners();
    try {
      await _fm.mute();
      await _fm.tune(87500);
      final found = <int>[];
      var last = 87500;
      while (found.length < 60) {
        final khz = await _fm.seek(up: true);
        if (khz <= last) break;
        found.add(khz);
        last = khz;
      }
      store.saveScan(found);
      await _fm.tune(resume);
      await _fm.output(speaker: speaker);
      if (found.isEmpty) error = 'No stations found. Try near a window.';
    } on FmException catch (failure) {
      _fail(failure.message);
    } finally {
      scanning = false;
      notifyListeners();
    }
  }

  Future<void> setSpeaker(bool value) async {
    speaker = value;
    notifyListeners();
    // Online stations; FM is routed by the FM engine below.
    await const MethodChannel('com.ryanheise.just_audio.methods')
        .invokeMethod<void>('setSpeaker', {'on': value});
    if (_fm.isOn && status == PlayerStatus.playing) {
      try {
        await _fm.output(speaker: value);
      } on FmException catch (failure) {
        _fail(failure.message);
      }
    }
  }

  @override
  Future<void> play() async {
    if (station != null) await playStation(station!);
  }

  @override
  Future<void> pause() => stop();

  @override
  Future<void> stop() async {
    _request++;
    _wanted = false;
    await _stopWeb();
    await _fm.stop();
    await (await AudioSession.instance).setActive(false);
    _set(PlayerStatus.stopped);
  }

  @override
  Future<void> skipToNext() => _skip(1);

  @override
  Future<void> skipToPrevious() => _skip(-1);

  /// FM seeks along the band; internet radio steps through favourites.
  Future<void> _skip(int step) async {
    if (station?.isFm ?? false) return seekFm(up: step > 0);
    final list = _queue.isNotEmpty
        ? _queue
        : store.favourites.where((item) => !item.isFm).toList();
    if (list.isEmpty) return;
    final at = list.indexWhere((item) => item.id == station?.id);
    await playStation(list[(at + step + list.length) % list.length], queue: list);
  }

  void _fail(String message) {
    _wanted = false;
    error = message;
    _stopWeb();
    _fm.stop();
    _set(PlayerStatus.stopped);
  }

  void _set(PlayerStatus next) {
    status = next;
    final active = next == PlayerStatus.playing || next == PlayerStatus.loading;
    playbackState.add(PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        active ? MediaControl.pause : MediaControl.play,
        MediaControl.skipToNext,
      ],
      androidCompactActionIndices: const [0, 1, 2],
      processingState: next == PlayerStatus.loading
          ? AudioProcessingState.loading
          : AudioProcessingState.ready,
      playing: active,
    ));
    notifyListeners();
  }
}

/// One of the three players, and the station it currently holds.
class _Slot {
  _Slot(this.player);

  final AudioPlayer player;
  Station? station;
}
