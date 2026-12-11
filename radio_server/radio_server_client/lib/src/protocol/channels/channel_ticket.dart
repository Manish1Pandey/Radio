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

/// Permission to join one channel.
abstract class ChannelTicket
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ChannelTicket._({
    required this.url,
    required this.token,
  });

  factory ChannelTicket({
    required String url,
    required String token,
  }) = _ChannelTicketImpl;

  factory ChannelTicket.fromJson(Map<String, dynamic> jsonSerialization) {
    return ChannelTicket(
      url: jsonSerialization['url'] as String,
      token: jsonSerialization['token'] as String,
    );
  }

  /// The LiveKit address to connect to.
  String url;

  /// A signed, short-lived pass for this phone and this channel only.
  String token;

  /// Returns a shallow copy of this [ChannelTicket]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ChannelTicket copyWith({
    String? url,
    String? token,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ChannelTicket',
      'url': url,
      'token': token,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ChannelTicket',
      'url': url,
      'token': token,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ChannelTicketImpl extends ChannelTicket {
  _ChannelTicketImpl({
    required String url,
    required String token,
  }) : super._(
         url: url,
         token: token,
       );

  /// Returns a shallow copy of this [ChannelTicket]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ChannelTicket copyWith({
    String? url,
    String? token,
  }) {
    return ChannelTicket(
      url: url ?? this.url,
      token: token ?? this.token,
    );
  }
}
