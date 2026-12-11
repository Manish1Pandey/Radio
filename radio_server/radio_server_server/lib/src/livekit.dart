import 'dart:convert';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

/// A room on the LiveKit server. Each channel is the room `ch-<number>`.
class LiveRoom {
  const LiveRoom({
    required this.name,
    required this.metadata,
    required this.participants,
    required this.publishers,
  });

  final String name;
  final String metadata;
  final int participants;
  final int publishers;

  int? get channel =>
      name.startsWith('ch-') ? int.tryParse(name.substring(3)) : null;
}

/// The part of LiveKit this app uses: signing passes and managing rooms.
class LiveKit {
  LiveKit({
    required this.key,
    required this.secret,
    required this.apiUrl,
    required this.publicUrl,
  });

  /// Reads the settings from `config/passwords.yaml`.
  factory LiveKit.of(Session session) {
    String need(String name) {
      final value = session.passwords[name];
      if (value == null || value.isEmpty) {
        throw StateError('Missing "$name" in config/passwords.yaml');
      }
      return value;
    }

    return LiveKit(
      key: need('livekitKey'),
      secret: need('livekitSecret'),
      apiUrl: need('livekitApiUrl'),
      publicUrl: need('livekitPublicUrl'),
    );
  }

  final String key;
  final String secret;

  /// Where this server reaches LiveKit.
  final String apiUrl;

  /// Where phones reach LiveKit.
  final String publicUrl;

  static String roomOf(int channel) => 'ch-$channel';

  String _sign(Map<String, dynamic> video,
      {required String identity,
      String? name,
      Duration lifetime = const Duration(hours: 6)}) {
    final token = JWT(
      {
        'video': video,
        'name': ?name,
      },
      issuer: key,
      subject: identity,
    );
    return token.sign(SecretKey(secret), expiresIn: lifetime);
  }

  /// A pass for [identity] to join [channel], to talk or only to listen.
  String pass({
    required int channel,
    required String identity,
    required bool talk,
    required String name,
  }) =>
      _sign(
        {
          'room': roomOf(channel),
          'roomJoin': true,
          'canPublish': talk,
          'canPublishData': false,
          'canSubscribe': true,
        },
        identity: identity,
        name: name,
      );

  Future<Map<String, dynamic>> _call(
    String method,
    Map<String, dynamic> body, {
    required Map<String, dynamic> grant,
  }) async {
    final response = await http
        .post(
          Uri.parse('$apiUrl/twirp/livekit.RoomService/$method'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization':
                'Bearer ${_sign(grant, identity: 'server', lifetime: const Duration(minutes: 1))}',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      throw StateError('LiveKit $method failed: ${response.statusCode}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  T? _either<T>(Map<String, dynamic> map, String snake, String camel) =>
      (map[snake] ?? map[camel]) as T?;

  Future<List<LiveRoom>> rooms() async {
    final reply = await _call('ListRooms', {}, grant: {'roomList': true});
    return [
      for (final room
          in (reply['rooms'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>())
        LiveRoom(
          name: room['name'] as String? ?? '',
          metadata: room['metadata'] as String? ?? '',
          participants:
              _either<num>(room, 'num_participants', 'numParticipants')?.toInt() ?? 0,
          publishers:
              _either<num>(room, 'num_publishers', 'numPublishers')?.toInt() ?? 0,
        ),
    ];
  }

  Future<void> createRoom(int channel, {required String metadata}) => _call(
        'CreateRoom',
        {
          'name': roomOf(channel),
          'metadata': metadata,
          'empty_timeout': 10,
          'departure_timeout': 10,
        },
        grant: {'roomCreate': true},
      );

  /// Identities in the channel.
  Future<List<String>> identities(int channel) async {
    final reply = await _call(
      'ListParticipants',
      {'room': roomOf(channel)},
      grant: {'roomAdmin': true, 'room': roomOf(channel)},
    );
    return [
      for (final person
          in (reply['participants'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>())
        person['identity'] as String? ?? '',
    ];
  }

  Future<void> closeRoom(int channel) => _call(
        'DeleteRoom',
        {'room': roomOf(channel)},
        grant: {'roomCreate': true},
      );
}
