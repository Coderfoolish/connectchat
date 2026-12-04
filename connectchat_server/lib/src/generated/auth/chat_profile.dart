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
import 'package:serverpod/serverpod.dart' as _is;

abstract class ChatProfile
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ChatProfile._({this.id, required this.authUserId, required this.username});

  factory ChatProfile({
    int? id,
    required _is.UuidValue authUserId,
    required String username,
  }) = _ChatProfileImpl;

  factory ChatProfile.fromJson(Map<String, dynamic> jsonSerialization) {
    return ChatProfile(
      id: jsonSerialization['id'] as int?,
      authUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      username: jsonSerialization['username'] as String,
    );
  }

  static final t = ChatProfileTable();

  static const db = ChatProfileRepository._();

  @override
  int? id;

  _is.UuidValue authUserId;

  String username;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ChatProfile]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ChatProfile copyWith({int? id, _is.UuidValue? authUserId, String? username});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ChatProfile',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'username': username,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static ChatProfileInclude include() {
    return ChatProfileInclude._();
  }

  static ChatProfileIncludeList includeList({
    _is.WhereExpressionBuilder<ChatProfileTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ChatProfileTable>? orderBy,
    _is.OrderByListBuilder<ChatProfileTable>? orderByList,
    ChatProfileInclude? include,
  }) {
    return ChatProfileIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ChatProfile.t),
      orderByList: orderByList?.call(ChatProfile.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ChatProfileImpl extends ChatProfile {
  _ChatProfileImpl({
    int? id,
    required _is.UuidValue authUserId,
    required String username,
  }) : super._(id: id, authUserId: authUserId, username: username);

  /// Returns a shallow copy of this [ChatProfile]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ChatProfile copyWith({
    Object? id = _Undefined,
    _is.UuidValue? authUserId,
    String? username,
  }) {
    return ChatProfile(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      username: username ?? this.username,
    );
  }
}

class ChatProfileUpdateTable extends _is.UpdateTable<ChatProfileTable> {
  ChatProfileUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> authUserId(
    _is.UuidValue value,
  ) => _is.ColumnValue(table.authUserId, value);

  _is.ColumnValue<String, String> username(String value) =>
      _is.ColumnValue(table.username, value);
}

class ChatProfileTable extends _is.Table<int?> {
  ChatProfileTable({super.tableRelation}) : super(tableName: 'chat_profile') {
    updateTable = ChatProfileUpdateTable(this);
    authUserId = _is.ColumnUuid('authUserId', this);
    username = _is.ColumnString('username', this);
  }

  late final ChatProfileUpdateTable updateTable;

  late final _is.ColumnUuid authUserId;

  late final _is.ColumnString username;

  @override
  List<_is.Column> get columns => [id, authUserId, username];
}

class ChatProfileInclude extends _is.IncludeObject {
  ChatProfileInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ChatProfile.t;
}

class ChatProfileIncludeList extends _is.IncludeList {
  ChatProfileIncludeList._({
    _is.WhereExpressionBuilder<ChatProfileTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ChatProfile.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ChatProfile.t;
}

class ChatProfileRepository {
  const ChatProfileRepository._();

  /// Returns a list of [ChatProfile]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<ChatProfile>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ChatProfileTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ChatProfileTable>? orderBy,
    _is.OrderByListBuilder<ChatProfileTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ChatProfile>(
      where: where?.call(ChatProfile.t),
      orderBy: orderBy?.call(ChatProfile.t),
      orderByList: orderByList?.call(ChatProfile.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ChatProfile]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `ChatProfile.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<ChatProfile>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ChatProfileTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ChatProfileTable>? orderBy,
    _is.OrderByListBuilder<ChatProfileTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ChatProfile>(
      where: where?.call(ChatProfile.t),
      orderBy: orderBy?.call(ChatProfile.t),
      orderByList: orderByList?.call(ChatProfile.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ChatProfile] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<ChatProfile?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ChatProfileTable>? where,
    int? offset,
    _is.OrderByBuilder<ChatProfileTable>? orderBy,
    _is.OrderByListBuilder<ChatProfileTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ChatProfile>(
      where: where?.call(ChatProfile.t),
      orderBy: orderBy?.call(ChatProfile.t),
      orderByList: orderByList?.call(ChatProfile.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ChatProfile] by its [id] or null if no such row exists.
  Future<ChatProfile?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ChatProfile>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ChatProfile]s in the list and returns the inserted rows.
  ///
  /// The returned [ChatProfile]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ChatProfile>> insert(
    _is.DatabaseSession session,
    List<ChatProfile> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ChatProfile>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ChatProfile] and returns the inserted row.
  ///
  /// The returned [ChatProfile] will have its `id` field set.
  Future<ChatProfile> insertRow(
    _is.DatabaseSession session,
    ChatProfile row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ChatProfile>(row, transaction: transaction);
  }

  /// Upserts all [ChatProfile]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [ChatProfile]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ChatProfile>> upsert(
    _is.DatabaseSession session,
    List<ChatProfile> rows, {
    required _is.ColumnSelections<ChatProfileTable> conflictColumns,
    _is.ColumnSelections<ChatProfileTable>? updateColumns,
    _is.WhereExpressionBuilder<ChatProfileTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ChatProfile>(
      rows,
      conflictColumns: conflictColumns(ChatProfile.t),
      updateColumns: updateColumns?.call(ChatProfile.t),
      updateWhere: updateWhere?.call(ChatProfile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ChatProfile] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [ChatProfile] will have its `id` field set.
  Future<ChatProfile?> upsertRow(
    _is.DatabaseSession session,
    ChatProfile row, {
    required _is.ColumnSelections<ChatProfileTable> conflictColumns,
    _is.ColumnSelections<ChatProfileTable>? updateColumns,
    _is.WhereExpressionBuilder<ChatProfileTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ChatProfile>(
      row,
      conflictColumns: conflictColumns(ChatProfile.t),
      updateColumns: updateColumns?.call(ChatProfile.t),
      updateWhere: updateWhere?.call(ChatProfile.t),
      transaction: transaction,
    );
  }

  /// Updates all [ChatProfile]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ChatProfile>> update(
    _is.DatabaseSession session,
    List<ChatProfile> rows, {
    _is.ColumnSelections<ChatProfileTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ChatProfile>(
      rows,
      columns: columns?.call(ChatProfile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ChatProfile]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ChatProfile> updateRow(
    _is.DatabaseSession session,
    ChatProfile row, {
    _is.ColumnSelections<ChatProfileTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ChatProfile>(
      row,
      columns: columns?.call(ChatProfile.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ChatProfile] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ChatProfile?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ChatProfileUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ChatProfile>(
      id,
      columnValues: columnValues(ChatProfile.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ChatProfile]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ChatProfile>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ChatProfileUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ChatProfileTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ChatProfileTable>? orderBy,
    _is.OrderByListBuilder<ChatProfileTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ChatProfile>(
      columnValues: columnValues(ChatProfile.t.updateTable),
      where: where(ChatProfile.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ChatProfile.t),
      orderByList: orderByList?.call(ChatProfile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ChatProfile]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ChatProfile>> delete(
    _is.DatabaseSession session,
    List<ChatProfile> rows, {
    _is.OrderByBuilder<ChatProfileTable>? orderBy,
    _is.OrderByListBuilder<ChatProfileTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ChatProfile>(
      rows,
      orderBy: orderBy?.call(ChatProfile.t),
      orderByList: orderByList?.call(ChatProfile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ChatProfile].
  Future<ChatProfile> deleteRow(
    _is.DatabaseSession session,
    ChatProfile row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ChatProfile>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ChatProfile>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ChatProfileTable> where,
    _is.OrderByBuilder<ChatProfileTable>? orderBy,
    _is.OrderByListBuilder<ChatProfileTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ChatProfile>(
      where: where(ChatProfile.t),
      orderBy: orderBy?.call(ChatProfile.t),
      orderByList: orderByList?.call(ChatProfile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ChatProfileTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ChatProfile>(
      where: where?.call(ChatProfile.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ChatProfile] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ChatProfileTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ChatProfile>(
      where: where(ChatProfile.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
