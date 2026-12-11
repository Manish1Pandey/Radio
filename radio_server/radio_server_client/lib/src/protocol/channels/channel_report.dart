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

/// A listener's report about a channel.
abstract class ChannelReport
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ChannelReport._({
    this.id,
    required this.channel,
    required this.deviceId,
    this.broadcasterId,
    required this.reason,
    required this.createdAt,
  });

  factory ChannelReport({
    int? id,
    required int channel,
    required String deviceId,
    String? broadcasterId,
    required String reason,
    required DateTime createdAt,
  }) = _ChannelReportImpl;

  factory ChannelReport.fromJson(Map<String, dynamic> jsonSerialization) {
    return ChannelReport(
      id: jsonSerialization['id'] as int?,
      channel: jsonSerialization['channel'] as int,
      deviceId: jsonSerialization['deviceId'] as String,
      broadcasterId: jsonSerialization['broadcasterId'] as String?,
      reason: jsonSerialization['reason'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int channel;

  /// The reporting phone.
  String deviceId;

  /// The broadcasting phone at the time, when known.
  String? broadcasterId;

  String reason;

  DateTime createdAt;

  /// Returns a shallow copy of this [ChannelReport]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ChannelReport copyWith({
    int? id,
    int? channel,
    String? deviceId,
    String? broadcasterId,
    String? reason,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ChannelReport',
      if (id != null) 'id': id,
      'channel': channel,
      'deviceId': deviceId,
      if (broadcasterId != null) 'broadcasterId': broadcasterId,
      'reason': reason,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ChannelReport',
      if (id != null) 'id': id,
      'channel': channel,
      'deviceId': deviceId,
      if (broadcasterId != null) 'broadcasterId': broadcasterId,
      'reason': reason,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ChannelReportImpl extends ChannelReport {
  _ChannelReportImpl({
    int? id,
    required int channel,
    required String deviceId,
    String? broadcasterId,
    required String reason,
    required DateTime createdAt,
  }) : super._(
         id: id,
         channel: channel,
         deviceId: deviceId,
         broadcasterId: broadcasterId,
         reason: reason,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ChannelReport]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ChannelReport copyWith({
    Object? id = _Undefined,
    int? channel,
    String? deviceId,
    Object? broadcasterId = _Undefined,
    String? reason,
    DateTime? createdAt,
  }) {
    return ChannelReport(
      id: id is int? ? id : this.id,
      channel: channel ?? this.channel,
      deviceId: deviceId ?? this.deviceId,
      broadcasterId: broadcasterId is String?
          ? broadcasterId
          : this.broadcasterId,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
