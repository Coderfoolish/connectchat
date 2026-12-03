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
import '../message/message_endpoint.dart' as _ihcf4vql;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'message': _ihcf4vql.MessageEndpoint()
        ..initialize(server, 'message', null),
    };
    connectors['message'] = _is.EndpointConnector(
      name: 'message',
      endpoint: endpoints['message']!,
      methodConnectors: {
        'history': _is.MethodConnector(
          name: 'history',
          params: {
            'afterId': _is.ParameterDescription(
              name: 'afterId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['message'] as _ihcf4vql.MessageEndpoint).history(
                session,
                params['afterId'],
              ),
        ),
        'send': _is.MethodConnector(
          name: 'send',
          params: {
            'clientId': _is.ParameterDescription(
              name: 'clientId',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'author': _is.ParameterDescription(
              name: 'author',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'body': _is.ParameterDescription(
              name: 'body',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['message'] as _ihcf4vql.MessageEndpoint).send(
                session,
                params['clientId'],
                params['author'],
                params['body'],
              ),
        ),
        'watch': _is.MethodStreamConnector(
          name: 'watch',
          params: {},
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['message'] as _ihcf4vql.MessageEndpoint).watch(
                session,
              ),
        ),
      },
    );
  }
}
