import 'package:drift/drift.dart';

part 'chat_database.g.dart';

@DataClassName('LocalMessage')
class LocalMessages extends Table {
  TextColumn get clientId => text()();
  TextColumn get author => text()();
  TextColumn get body => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get serverId => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {clientId};
}

class SyncCursors extends Table {
  TextColumn get room => text()();
  IntColumn get lastId => integer()();

  @override
  Set<Column<Object>> get primaryKey => {room};
}

@DriftDatabase(tables: [LocalMessages, SyncCursors])
class ChatDatabase extends _$ChatDatabase {
  ChatDatabase(super.executor);

  @override
  int get schemaVersion => 1;
}
