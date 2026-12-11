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

/// A phone that may no longer broadcast or listen.
abstract class BlockedDevice
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  BlockedDevice._({
    this.id,
    required this.deviceId,
    required this.reason,
    required this.createdAt,
  });

  factory BlockedDevice({
    int? id,
    required String deviceId,
    required String reason,
    required DateTime createdAt,
  }) = _BlockedDeviceImpl;

  factory BlockedDevice.fromJson(Map<String, dynamic> jsonSerialization) {
    return BlockedDevice(
      id: jsonSerialization['id'] as int?,
      deviceId: jsonSerialization['deviceId'] as String,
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

  /// The random id the app generated for this install.
  String deviceId;

  String reason;

  DateTime createdAt;

  /// Returns a shallow copy of this [BlockedDevice]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  BlockedDevice copyWith({
    int? id,
    String? deviceId,
    String? reason,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BlockedDevice',
      if (id != null) 'id': id,
      'deviceId': deviceId,
      'reason': reason,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BlockedDevice',
      if (id != null) 'id': id,
      'deviceId': deviceId,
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

class _BlockedDeviceImpl extends BlockedDevice {
  _BlockedDeviceImpl({
    int? id,
    required String deviceId,
    required String reason,
    required DateTime createdAt,
  }) : super._(
         id: id,
         deviceId: deviceId,
         reason: reason,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [BlockedDevice]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  BlockedDevice copyWith({
    Object? id = _Undefined,
    String? deviceId,
    String? reason,
    DateTime? createdAt,
  }) {
    return BlockedDevice(
      id: id is int? ? id : this.id,
      deviceId: deviceId ?? this.deviceId,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
