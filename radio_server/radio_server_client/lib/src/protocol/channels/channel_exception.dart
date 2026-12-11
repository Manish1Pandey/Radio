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

/// A refusal the app can show to the person, such as "Channel 7 is already on air."
abstract class ChannelException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  ChannelException._({required this.message});

  factory ChannelException({required String message}) = _ChannelExceptionImpl;

  factory ChannelException.fromJson(Map<String, dynamic> jsonSerialization) {
    return ChannelException(message: jsonSerialization['message'] as String);
  }

  String message;

  /// Returns a shallow copy of this [ChannelException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ChannelException copyWith({String? message});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ChannelException',
      'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ChannelException',
      'message': message,
    };
  }

  @override
  String toString() {
    return 'ChannelException(message: $message)';
  }
}

class _ChannelExceptionImpl extends ChannelException {
  _ChannelExceptionImpl({required String message}) : super._(message: message);

  /// Returns a shallow copy of this [ChannelException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ChannelException copyWith({String? message}) {
    return ChannelException(message: message ?? this.message);
  }
}
