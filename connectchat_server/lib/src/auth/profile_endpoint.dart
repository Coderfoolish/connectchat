import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

class ProfileEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<String?> me(Session session) async =>
      (await findChatProfile(session))?.username;

  Future<String?> create(Session session, String username) async {
    final normalized = username.trim().toLowerCase();
    if (!RegExp(r'^[a-z0-9_]{3,24}$').hasMatch(normalized)) {
      throw ArgumentError('Invalid username');
    }
    final userId = UuidValue.fromString(session.authenticated!.userIdentifier);
    return session.db.transaction((transaction) async {
      await session.db.unsafeQuery(
        'SELECT pg_advisory_xact_lock(21934076)',
        transaction: transaction,
      );
      final existing = await findChatProfile(session, transaction: transaction);
      if (existing != null) return existing.username;
      final taken = await ChatProfile.db.findFirstRow(
        session,
        where: (table) => table.username.equals(normalized),
        transaction: transaction,
      );
      if (taken != null) return null;
      final profile = await ChatProfile.db.insertRow(
        session,
        ChatProfile(authUserId: userId, username: normalized),
        transaction: transaction,
      );
      return profile.username;
    });
  }
}

Future<ChatProfile?> findChatProfile(
  Session session, {
  Transaction? transaction,
}) {
  final userId = UuidValue.fromString(session.authenticated!.userIdentifier);
  return ChatProfile.db.findFirstRow(
    session,
    where: (table) => table.authUserId.equals(userId),
    transaction: transaction,
  );
}
