import 'package:serverpod/serverpod.dart';

import '../auth/profile_endpoint.dart';
import '../generated/protocol.dart';

const _channel = 'connectchat.lobby';

class MessageEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<List<ChatMessage>> history(Session session, int afterId) {
    return ChatMessage.db.find(
      session,
      where: (table) => table.id > afterId,
      orderBy: (table) => table.id,
      limit: 100,
    );
  }

  Stream<ChatMessage> watch(Session session) {
    return session.messages.createStream<ChatMessage>(_channel);
  }

  Future<ChatMessage> send(
    Session session,
    String clientId,
    String author,
    String body,
  ) async {
    final profile = await findChatProfile(session);
    if (profile == null || profile.username != author) {
      throw ArgumentError('Invalid chat profile');
    }
    body = body.trim();
    if (!RegExp(r'^[a-f0-9-]{36}$').hasMatch(clientId) ||
        body.isEmpty ||
        body.length > 2000) {
      throw ArgumentError('Invalid message');
    }

    final message = await session.db.transaction((transaction) async {
      // Serializes commits so the history cursor cannot skip a late commit.
      await session.db.unsafeQuery(
        'SELECT pg_advisory_xact_lock(21934075)',
        transaction: transaction,
      );
      final existing = await ChatMessage.db.findFirstRow(
        session,
        where: (table) => table.clientId.equals(clientId),
        transaction: transaction,
      );
      if (existing != null) {
        if (existing.authUserId != profile.authUserId) {
          throw ArgumentError('Invalid message ID');
        }
        return existing;
      }

      return ChatMessage.db.insertRow(
        session,
        ChatMessage(
          clientId: clientId,
          author: profile.username,
          authUserId: profile.authUserId,
          body: body,
          createdAt: DateTime.now().toUtc(),
        ),
        transaction: transaction,
      );
    });

    await session.messages.postMessage(_channel, message);
    return message;
  }
}
