/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// A channel that is on air now.
abstract class LiveChannel
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LiveChannel._({
    required this.number,
    required this.name,
    required this.broadcasterId,
    required this.listeners,
  });

  factory LiveChannel({
    required int number,
    required String name,
    required String broadcasterId,
    required int listeners,
  }) = _LiveChannelImpl;

  factory LiveChannel.fromJson(Map<String, dynamic> jsonSerialization) {
    return LiveChannel(
      number: jsonSerialization['number'] as int,
      name: jsonSerialization['name'] as String,
      broadcasterId: jsonSerialization['broadcasterId'] as String,
      listeners: jsonSerialization['listeners'] as int,
    );
  }

  int number;

  String name;

  /// Lets a listener block this broadcaster on their own phone.
  String broadcasterId;

  int listeners;

  /// Returns a shallow copy of this [LiveChannel]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LiveChannel copyWith({
    int? number,
    String? name,
    String? broadcasterId,
    int? listeners,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LiveChannel',
      'number': number,
      'name': name,
      'broadcasterId': broadcasterId,
      'listeners': listeners,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LiveChannel',
      'number': number,
      'name': name,
      'broadcasterId': broadcasterId,
      'listeners': listeners,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _LiveChannelImpl extends LiveChannel {
  _LiveChannelImpl({
    required int number,
    required String name,
    required String broadcasterId,
    required int listeners,
  }) : super._(
         number: number,
         name: name,
         broadcasterId: broadcasterId,
         listeners: listeners,
       );

  /// Returns a shallow copy of this [LiveChannel]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LiveChannel copyWith({
    int? number,
    String? name,
    String? broadcasterId,
    int? listeners,
  }) {
    return LiveChannel(
      number: number ?? this.number,
      name: name ?? this.name,
      broadcasterId: broadcasterId ?? this.broadcasterId,
      listeners: listeners ?? this.listeners,
    );
  }
}
