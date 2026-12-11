import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:radio_server_client/radio_server_client.dart' as api;

import '../nearby/background.dart';
import '../store.dart';

/// Broadcasting and listening over the internet. The Radio server decides who may
/// join and lists what is live; LiveKit carries the audio.
class Internet extends ChangeNotifier {
  Internet(this.store) {
    if (serverUrl.isNotEmpty) _client = api.Client(serverUrl);
  }

  /// Set when building: `--dart-define=SERVER_URL=https://radio.example.com/`
  static const serverUrl = String.fromEnvironment('SERVER_URL');

  final Store store;
  api.Client? _client;

  bool get available => serverUrl.isNotEmpty;

  /// Called before this starts to play, so other audio can stop.
  VoidCallback? onStart;

  String? error;
  String? notice;

  // Finding
  Timer? _poll;
  bool finding = false;
  List<api.LiveChannel> _live = const [];

  /// Channels on air, minus broadcasters this person has blocked.
  List<api.LiveChannel> get channels => [
    for (final channel in _live)
      if (!store.blockedBroadcasters.contains(channel.broadcasterId)) channel,
  ];

  // Session
  Room? _room;
  EventsListener<RoomEvent>? _events;
  int? liveChannel;
  api.LiveChannel? tuned;

  bool get live => liveChannel != null;
  bool get listening => tuned != null;
  int get listeners => _room?.remoteParticipants.length ?? 0;

  String get _device {
    var id = store.deviceId;
    if (id.isEmpty) {
      final random = Random.secure();
      id = List.generate(
        24,
        (_) => random.nextInt(16).toRadixString(16),
      ).join();
      store.deviceId = id;
    }
    return id;
  }

  String _say(Object failure) => failure is api.ChannelException
      ? failure.message
      : 'Cannot reach the server. Check your internet.';

  Future<void> startFinding() async {
    if (finding || !available) return;
    finding = true;
    await _refresh();
    if (!finding) return; // stopped while the first look was running
    _poll = Timer.periodic(const Duration(seconds: 5), (_) => _refresh());
  }

  Future<void> _refresh() async {
    try {
      _live = await _client!.channel.live();
      if (error != null && !live && !listening) error = null;
    } catch (failure) {
      _live = const [];
      if (!live && !listening) error = _say(failure);
    }
    notifyListeners();
  }

  void stopFinding() {
    _poll?.cancel();
    _poll = null;
    finding = false;
  }

  Future<Room> _join(api.ChannelTicket ticket, {required bool talk}) async {
    final room = Room();
    _room = room;
    _events = room.createListener()
      ..on<RoomDisconnectedEvent>((_) => _ended('You were disconnected.'))
      ..on<ParticipantConnectedEvent>((_) => notifyListeners())
      ..on<ParticipantDisconnectedEvent>((event) {
        if (!talk && event.participant.identity.startsWith('b:')) {
          _ended('The broadcast ended.');
        }
        notifyListeners();
      });
    await room.connect(ticket.url, ticket.token);
    return room;
  }

  Future<void> broadcast({required int channel, required String name}) async {
    if (live || !available) return;
    error = null;
    onStart?.call();
    await stopListening();
    try {
      final ticket = await _client!.channel.broadcast(_device, channel, name);
      await Background.start(
        'Broadcasting on channel $channel',
        microphone: true,
      );
      final room = await _join(ticket, talk: true);
      await room.localParticipant?.setMicrophoneEnabled(true);
      liveChannel = channel;
    } catch (failure) {
      error = _say(failure);
      await stopBroadcast();
    }
    notifyListeners();
  }

  Future<void> stopBroadcast() async {
    if (!live && _room == null) return;
    liveChannel = null;
    await _leave();
  }

  Future<void> listen(api.LiveChannel channel) async {
    if (!available) return;
    error = null;
    onStart?.call();
    await stopBroadcast();
    await stopListening();
    tuned = channel;
    notifyListeners();
    try {
      final ticket = await _client!.channel.listen(_device, channel.number);
      await Background.start(
        'Listening to channel ${channel.number}',
        microphone: false,
      );
      await _join(ticket, talk: false);
      await AudioManager.instance.setSpeakerOutputPreferred(true);
    } catch (failure) {
      error = _say(failure);
      await stopListening();
    }
    notifyListeners();
  }

  Future<void> stopListening() async {
    if (tuned == null) return;
    tuned = null;
    await _leave();
  }

  void _ended(String message) {
    if (!live && !listening) return;
    liveChannel = null;
    tuned = null;
    error = message;
    _leave();
    notifyListeners();
  }

  Future<void> _leave() async {
    final room = _room;
    final events = _events;
    _room = null;
    _events = null;
    await events?.dispose();
    if (room != null) {
      await room.disconnect();
      await room.dispose();
    }
    await Background.stop();
    notifyListeners();
  }

  Future<void> report(api.LiveChannel channel) async {
    try {
      await _client!.channel.report(
        _device,
        channel.number,
        channel.broadcasterId,
        'Reported by a listener',
      );
      notice = 'Reported. Thank you.';
    } catch (failure) {
      error = _say(failure);
    }
    notifyListeners();
  }

  /// Hides a broadcaster on this phone only.
  Future<void> block(api.LiveChannel channel) async {
    if (tuned?.number == channel.number) await stopListening();
    store.blockBroadcaster(channel.broadcasterId);
    notice = 'Blocked on this phone.';
    notifyListeners();
  }

  Future<void> stopAll() async {
    await stopBroadcast();
    await stopListening();
  }
}
