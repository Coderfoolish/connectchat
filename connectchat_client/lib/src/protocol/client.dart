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

import 'package:connectchat_client/src/protocol/message/chat_message.dart'
    as _ivk65rbs;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

import 'protocol.dart' as _il2as5qe;

/// {@category Endpoint}
class EndpointMessage extends _isc.EndpointRef {
  EndpointMessage(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'message';

  _ida.Future<List<_ivk65rbs.ChatMessage>> history(int afterId) =>
      caller.callServerEndpoint<List<_ivk65rbs.ChatMessage>>(
        'message',
        'history',
        {'afterId': afterId},
      );

  _ida.Stream<_ivk65rbs.ChatMessage> watch() =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_ivk65rbs.ChatMessage>,
        _ivk65rbs.ChatMessage
      >('message', 'watch', {}, {});

  _ida.Future<_ivk65rbs.ChatMessage> send(
    String clientId,
    String author,
    String body,
  ) => caller.callServerEndpoint<_ivk65rbs.ChatMessage>('message', 'send', {
    'clientId': clientId,
    'author': author,
    'body': body,
  });
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(_isc.MethodCallContext, Object, StackTrace)? onFailedCall,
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
       ) {
    message = EndpointMessage(this);
  }

  late final EndpointMessage message;

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {'message': message};

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
