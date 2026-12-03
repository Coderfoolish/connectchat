import 'package:connectchat_client/connectchat_client.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/chat_database.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../mappers/message_mapper.dart';

class DriftChatRepository implements ChatRepository {
  DriftChatRepository(this._db, this._client);

  static const _room = 'lobby';
  final ChatDatabase _db;
  final Client _client;
  Future<void>? _sync;
  bool _syncRequested = false;

  @override
  Stream<List<Message>> watchMessages() {
    final query = _db.select(_db.localMessages)
      ..orderBy([
        (row) => OrderingTerm(expression: row.serverId.isNull()),
        (row) => OrderingTerm.asc(row.serverId),
        (row) => OrderingTerm.asc(const CustomExpression<int>('rowid')),
        (row) => OrderingTerm.asc(row.clientId),
      ]);
    return query.watch().map((rows) => rows.map(toDomain).toList());
  }

  @override
  Stream<void> watchRemoteChanges() => _client.message.watch().map((_) {});

  @override
  Future<void> enqueue(String author, String body) async {
    author = author.trim();
    body = body.trim();
    if (author.isEmpty ||
        author.length > 40 ||
        body.isEmpty ||
        body.length > 2000) {
      throw ArgumentError('Invalid message');
    }

    await _db
        .into(_db.localMessages)
        .insert(
          LocalMessage(
            clientId: const Uuid().v4(),
            author: author,
            body: body,
            createdAt: DateTime.now().toUtc(),
          ),
        );
  }

  @override
  Future<void> synchronize() {
    _syncRequested = true;
    return _sync ??= _drainSyncRequests().whenComplete(() => _sync = null);
  }

  Future<void> _drainSyncRequests() async {
    while (_syncRequested) {
      _syncRequested = false;
      await _synchronize();
    }
  }

  Future<void> _synchronize() async {
    final outbox =
        await (_db.select(_db.localMessages)
              ..where((row) => row.serverId.isNull())
              ..orderBy([
                (row) => OrderingTerm.asc(const CustomExpression<int>('rowid')),
              ]))
            .get();

    for (final row in outbox) {
      final confirmed = await _client.message.send(
        row.clientId,
        row.author,
        row.body,
      );
      await _db
          .into(_db.localMessages)
          .insertOnConflictUpdate(toLocal(confirmed));
    }

    final checkpoint = await (_db.select(
      _db.syncCursors,
    )..where((row) => row.room.equals(_room))).getSingleOrNull();
    var cursor = checkpoint?.lastId ?? 0;
    while (true) {
      final page = await _client.message.history(cursor);
      if (page.isEmpty) return;
      cursor = page.last.id!;
      await _db.transaction(() async {
        await _db.batch((batch) {
          batch.insertAllOnConflictUpdate(_db.localMessages, page.map(toLocal));
        });
        await _db
            .into(_db.syncCursors)
            .insertOnConflictUpdate(SyncCursor(room: _room, lastId: cursor));
      });
      if (page.length < 100) return;
    }
  }
}
