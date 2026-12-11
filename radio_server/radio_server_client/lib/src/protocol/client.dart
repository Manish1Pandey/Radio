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
import 'dart:async' as _ida;
import 'package:http/http.dart' as _i85jenna;
import 'package:radio_server_client/src/protocol/channels/channel_report.dart'
    as _ilmqq0ua;
import 'package:radio_server_client/src/protocol/channels/channel_ticket.dart'
    as _i0q6m9wq;
import 'package:radio_server_client/src/protocol/channels/live_channel.dart'
    as _ig6az0gx;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// Internet broadcast channels. LiveKit carries the audio; this decides who may
/// join, lists what is live and handles reports.
/// {@category Endpoint}
class EndpointChannel extends _isc.EndpointRef {
  EndpointChannel(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'channel';

  /// Channels on air now, lowest number first.
  _ida.Future<List<_ig6az0gx.LiveChannel>> live() =>
      caller.callServerEndpoint<List<_ig6az0gx.LiveChannel>>(
        'channel',
        'live',
        {},
      );

  /// Permission to broadcast on [channel]. Refused if someone else is on air there.
  _ida.Future<_i0q6m9wq.ChannelTicket> broadcast(
    String deviceId,
    int channel,
    String name,
  ) => caller.callServerEndpoint<_i0q6m9wq.ChannelTicket>(
    'channel',
    'broadcast',
    {
      'deviceId': deviceId,
      'channel': channel,
      'name': name,
    },
  );

  /// Permission to listen to [channel].
  _ida.Future<_i0q6m9wq.ChannelTicket> listen(
    String deviceId,
    int channel,
  ) => caller.callServerEndpoint<_i0q6m9wq.ChannelTicket>(
    'channel',
    'listen',
    {
      'deviceId': deviceId,
      'channel': channel,
    },
  );

  /// Records a listener's report. Reports are read by the person running the server.
  _ida.Future<void> report(
    String deviceId,
    int channel,
    String? broadcasterId,
    String reason,
  ) => caller.callServerEndpoint<void>(
    'channel',
    'report',
    {
      'deviceId': deviceId,
      'channel': channel,
      'broadcasterId': broadcasterId,
      'reason': reason,
    },
  );

  /// Admin: puts a channel off air and keeps it closed for [minutes].
  /// With [blockBroadcaster] the phone that was on air is blocked for good.
  _ida.Future<void> close(
    String adminKey,
    int channel,
    int minutes,
    bool blockBroadcaster,
  ) => caller.callServerEndpoint<void>(
    'channel',
    'close',
    {
      'adminKey': adminKey,
      'channel': channel,
      'minutes': minutes,
      'blockBroadcaster': blockBroadcaster,
    },
  );

  /// Admin: lets a blocked phone back in.
  _ida.Future<void> unblock(
    String adminKey,
    String deviceId,
  ) => caller.callServerEndpoint<void>(
    'channel',
    'unblock',
    {
      'adminKey': adminKey,
      'deviceId': deviceId,
    },
  );

  /// Admin: the latest reports, newest first.
  _ida.Future<List<_ilmqq0ua.ChannelReport>> reports(String adminKey) =>
      caller.callServerEndpoint<List<_ilmqq0ua.ChannelReport>>(
        'channel',
        'reports',
        {'adminKey': adminKey},
      );
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointChannel channel = EndpointChannel(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {'channel': channel};

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
