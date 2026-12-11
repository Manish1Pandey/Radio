import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../livekit.dart';

/// Internet broadcast channels. LiveKit carries the audio; this decides who may
/// join, lists what is live and handles reports.
class ChannelEndpoint extends Endpoint {
  static const _firstChannel = 1;
  static const _lastChannel = 999;

  void _check(int channel) {
    if (channel < _firstChannel || channel > _lastChannel) {
      throw ChannelException(message: 'Channel must be from $_firstChannel to $_lastChannel.');
    }
  }

  void _checkDevice(String deviceId) {
    if (deviceId.length < 8 || deviceId.length > 64) {
      throw ChannelException(message: 'Bad device id.');
    }
  }

  Future<void> _allow(Session session, String deviceId, int channel) async {
    final blocked = await BlockedDevice.db.findFirstRow(
      session,
      where: (t) => t.deviceId.equals(deviceId),
    );
    if (blocked != null) {
      throw ChannelException(message: 'This phone has been blocked from broadcasting.');
    }
    final closed = await ClosedChannel.db.findFirstRow(
      session,
      where: (t) => t.channel.equals(channel) & (t.until > DateTime.now().toUtc()),
    );
    if (closed != null) {
      throw ChannelException(message: 'This channel is closed for now.');
    }
  }

  /// Channels on air now, lowest number first.
  Future<List<LiveChannel>> live(Session session) async {
    final rooms = await LiveKit.of(session).rooms();
    final result = <LiveChannel>[];
    for (final room in rooms) {
      final number = room.channel;
      if (number == null || room.publishers == 0) continue;
      var name = '';
      var broadcaster = '';
      try {
        final meta = jsonDecode(room.metadata) as Map<String, dynamic>;
        name = meta['name'] as String? ?? '';
        broadcaster = meta['id'] as String? ?? '';
      } catch (_) {}
      result.add(LiveChannel(
        number: number,
        name: name,
        broadcasterId: broadcaster,
        listeners: (room.participants - room.publishers).clamp(0, 1 << 30),
      ));
    }
    result.sort((a, b) => a.number.compareTo(b.number));
    return result;
  }

  /// Permission to broadcast on [channel]. Refused if someone else is on air there.
  Future<ChannelTicket> broadcast(
    Session session,
    String deviceId,
    int channel,
    String name,
  ) async {
    _check(channel);
    _checkDevice(deviceId);
    await _allow(session, deviceId, channel);
    final livekit = LiveKit.of(session);
    final someoneElse = (await livekit.identities(channel))
        .any((identity) => identity.startsWith('b:') && identity != 'b:$deviceId');
    if (someoneElse) {
      throw ChannelException(message: 'Channel $channel is already on air.');
    }
    final cleanName = name.trim().isEmpty
        ? 'Guest'
        : name.trim().substring(0, name.trim().length.clamp(0, 30));
    await livekit.createRoom(
      channel,
      metadata: jsonEncode({'name': cleanName, 'id': deviceId}),
    );
    return ChannelTicket(
      url: livekit.publicUrl,
      token: livekit.pass(
        channel: channel,
        identity: 'b:$deviceId',
        talk: true,
        name: cleanName,
      ),
    );
  }

  /// Permission to listen to [channel].
  Future<ChannelTicket> listen(
    Session session,
    String deviceId,
    int channel,
  ) async {
    _check(channel);
    _checkDevice(deviceId);
    await _allow(session, deviceId, channel);
    final livekit = LiveKit.of(session);
    return ChannelTicket(
      url: livekit.publicUrl,
      token: livekit.pass(
        channel: channel,
        identity: 'l:$deviceId',
        talk: false,
        name: 'Listener',
      ),
    );
  }

  /// Records a listener's report. Reports are read by the person running the server.
  Future<void> report(
    Session session,
    String deviceId,
    int channel,
    String? broadcasterId,
    String reason,
  ) async {
    _check(channel);
    _checkDevice(deviceId);
    await ChannelReport.db.insertRow(
      session,
      ChannelReport(
        channel: channel,
        deviceId: deviceId,
        broadcasterId: broadcasterId,
        reason: reason.trim().substring(0, reason.trim().length.clamp(0, 200)),
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  void _admin(Session session, String key) {
    final expected = session.passwords['adminKey'];
    if (expected == null || expected.isEmpty || key != expected) {
      throw ChannelException(message: 'Not allowed.');
    }
  }

  /// Admin: puts a channel off air and keeps it closed for [minutes].
  /// With [blockBroadcaster] the phone that was on air is blocked for good.
  Future<void> close(
    Session session,
    String adminKey,
    int channel,
    int minutes,
    bool blockBroadcaster,
  ) async {
    _admin(session, adminKey);
    _check(channel);
    final livekit = LiveKit.of(session);
    if (blockBroadcaster) {
      for (final identity in await livekit.identities(channel)) {
        if (!identity.startsWith('b:')) continue;
        final deviceId = identity.substring(2);
        final known = await BlockedDevice.db.findFirstRow(
          session,
          where: (t) => t.deviceId.equals(deviceId),
        );
        if (known == null) {
          await BlockedDevice.db.insertRow(
            session,
            BlockedDevice(
              deviceId: deviceId,
              reason: 'Channel $channel closed by admin',
              createdAt: DateTime.now().toUtc(),
            ),
          );
        }
      }
    }
    if (minutes > 0) {
      await ClosedChannel.db.insertRow(
        session,
        ClosedChannel(
          channel: channel,
          until: DateTime.now().toUtc().add(Duration(minutes: minutes)),
          reason: 'Closed by admin',
        ),
      );
    }
    await livekit.closeRoom(channel);
  }

  /// Admin: lets a blocked phone back in.
  Future<void> unblock(Session session, String adminKey, String deviceId) async {
    _admin(session, adminKey);
    await BlockedDevice.db.deleteWhere(
      session,
      where: (t) => t.deviceId.equals(deviceId),
    );
  }

  /// Admin: the latest reports, newest first.
  Future<List<ChannelReport>> reports(Session session, String adminKey) async {
    _admin(session, adminKey);
    return ChannelReport.db.find(
      session,
      orderByList: (t) => [t.createdAt.desc()],
      limit: 100,
    );
  }
}
