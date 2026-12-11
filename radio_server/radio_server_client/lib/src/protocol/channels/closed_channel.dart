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

/// A channel number that is shut for a while.
abstract class ClosedChannel
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ClosedChannel._({
    this.id,
    required this.channel,
    required this.until,
    required this.reason,
  });

  factory ClosedChannel({
    int? id,
    required int channel,
    required DateTime until,
    required String reason,
  }) = _ClosedChannelImpl;

  factory ClosedChannel.fromJson(Map<String, dynamic> jsonSerialization) {
    return ClosedChannel(
      id: jsonSerialization['id'] as int?,
      channel: jsonSerialization['channel'] as int,
      until: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['until']),
      reason: jsonSerialization['reason'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int channel;

  DateTime until;

  String reason;

  /// Returns a shallow copy of this [ClosedChannel]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ClosedChannel copyWith({
    int? id,
    int? channel,
    DateTime? until,
    String? reason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ClosedChannel',
      if (id != null) 'id': id,
      'channel': channel,
      'until': until.toJson(),
      'reason': reason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ClosedChannel',
      if (id != null) 'id': id,
      'channel': channel,
      'until': until.toJson(),
      'reason': reason,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ClosedChannelImpl extends ClosedChannel {
  _ClosedChannelImpl({
    int? id,
    required int channel,
    required DateTime until,
    required String reason,
  }) : super._(
         id: id,
         channel: channel,
         until: until,
         reason: reason,
       );

  /// Returns a shallow copy of this [ClosedChannel]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ClosedChannel copyWith({
    Object? id = _Undefined,
    int? channel,
    DateTime? until,
    String? reason,
  }) {
    return ClosedChannel(
      id: id is int? ? id : this.id,
      channel: channel ?? this.channel,
      until: until ?? this.until,
      reason: reason ?? this.reason,
    );
  }
}
