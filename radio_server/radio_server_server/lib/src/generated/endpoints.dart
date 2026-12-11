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
import 'package:serverpod/serverpod.dart' as _is;
import '../channels/channel_endpoint.dart' as _i3mtetwa;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'channel': _i3mtetwa.ChannelEndpoint()
        ..initialize(
          server,
          'channel',
          null,
        ),
    };
    connectors['channel'] = _is.EndpointConnector(
      name: 'channel',
      endpoint: endpoints['channel']!,
      methodConnectors: {
        'live': _is.MethodConnector(
          name: 'live',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['channel'] as _i3mtetwa.ChannelEndpoint)
                  .live(session),
        ),
        'broadcast': _is.MethodConnector(
          name: 'broadcast',
          params: {
            'deviceId': _is.ParameterDescription(
              name: 'deviceId',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'channel': _is.ParameterDescription(
              name: 'channel',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['channel'] as _i3mtetwa.ChannelEndpoint).broadcast(
                    session,
                    params['deviceId'],
                    params['channel'],
                    params['name'],
                  ),
        ),
        'listen': _is.MethodConnector(
          name: 'listen',
          params: {
            'deviceId': _is.ParameterDescription(
              name: 'deviceId',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'channel': _is.ParameterDescription(
              name: 'channel',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['channel'] as _i3mtetwa.ChannelEndpoint).listen(
                    session,
                    params['deviceId'],
                    params['channel'],
                  ),
        ),
        'report': _is.MethodConnector(
          name: 'report',
          params: {
            'deviceId': _is.ParameterDescription(
              name: 'deviceId',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'channel': _is.ParameterDescription(
              name: 'channel',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'broadcasterId': _is.ParameterDescription(
              name: 'broadcasterId',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['channel'] as _i3mtetwa.ChannelEndpoint).report(
                    session,
                    params['deviceId'],
                    params['channel'],
                    params['broadcasterId'],
                    params['reason'],
                  ),
        ),
        'close': _is.MethodConnector(
          name: 'close',
          params: {
            'adminKey': _is.ParameterDescription(
              name: 'adminKey',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'channel': _is.ParameterDescription(
              name: 'channel',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'minutes': _is.ParameterDescription(
              name: 'minutes',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'blockBroadcaster': _is.ParameterDescription(
              name: 'blockBroadcaster',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['channel'] as _i3mtetwa.ChannelEndpoint).close(
                    session,
                    params['adminKey'],
                    params['channel'],
                    params['minutes'],
                    params['blockBroadcaster'],
                  ),
        ),
        'unblock': _is.MethodConnector(
          name: 'unblock',
          params: {
            'adminKey': _is.ParameterDescription(
              name: 'adminKey',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'deviceId': _is.ParameterDescription(
              name: 'deviceId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['channel'] as _i3mtetwa.ChannelEndpoint).unblock(
                    session,
                    params['adminKey'],
                    params['deviceId'],
                  ),
        ),
        'reports': _is.MethodConnector(
          name: 'reports',
          params: {
            'adminKey': _is.ParameterDescription(
              name: 'adminKey',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['channel'] as _i3mtetwa.ChannelEndpoint).reports(
                    session,
                    params['adminKey'],
                  ),
        ),
      },
    );
  }
}
