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

abstract class ExternalEventCache
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ExternalEventCache._({
    this.id,
    required this.venueKey,
    required this.payload,
    required this.refreshedAt,
  });

  factory ExternalEventCache({
    int? id,
    required String venueKey,
    required String payload,
    required DateTime refreshedAt,
  }) = _ExternalEventCacheImpl;

  factory ExternalEventCache.fromJson(Map<String, dynamic> jsonSerialization) {
    return ExternalEventCache(
      id: jsonSerialization['id'] as int?,
      venueKey: jsonSerialization['venueKey'] as String,
      payload: jsonSerialization['payload'] as String,
      refreshedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['refreshedAt'],
      ),
    );
  }

  static final t = ExternalEventCacheTable();

  static const db = ExternalEventCacheRepository._();

  @override
  int? id;

  String venueKey;

  String payload;

  DateTime refreshedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ExternalEventCache]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ExternalEventCache copyWith({
    int? id,
    String? venueKey,
    String? payload,
    DateTime? refreshedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ExternalEventCache',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      'payload': payload,
      'refreshedAt': refreshedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ExternalEventCache',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      'payload': payload,
      'refreshedAt': refreshedAt.toJson(),
    };
  }

  static ExternalEventCacheInclude include() {
    return ExternalEventCacheInclude._();
  }

  static ExternalEventCacheIncludeList includeList({
    _is.WhereExpressionBuilder<ExternalEventCacheTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExternalEventCacheTable>? orderBy,
    _is.OrderByListBuilder<ExternalEventCacheTable>? orderByList,
    ExternalEventCacheInclude? include,
  }) {
    return ExternalEventCacheIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ExternalEventCache.t),
      orderByList: orderByList?.call(ExternalEventCache.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExternalEventCacheImpl extends ExternalEventCache {
  _ExternalEventCacheImpl({
    int? id,
    required String venueKey,
    required String payload,
    required DateTime refreshedAt,
  }) : super._(
         id: id,
         venueKey: venueKey,
         payload: payload,
         refreshedAt: refreshedAt,
       );

  /// Returns a shallow copy of this [ExternalEventCache]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ExternalEventCache copyWith({
    Object? id = _Undefined,
    String? venueKey,
    String? payload,
    DateTime? refreshedAt,
  }) {
    return ExternalEventCache(
      id: id is int? ? id : this.id,
      venueKey: venueKey ?? this.venueKey,
      payload: payload ?? this.payload,
      refreshedAt: refreshedAt ?? this.refreshedAt,
    );
  }
}

class ExternalEventCacheUpdateTable
    extends _is.UpdateTable<ExternalEventCacheTable> {
  ExternalEventCacheUpdateTable(super.table);

  _is.ColumnValue<String, String> venueKey(String value) => _is.ColumnValue(
    table.venueKey,
    value,
  );

  _is.ColumnValue<String, String> payload(String value) => _is.ColumnValue(
    table.payload,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> refreshedAt(DateTime value) =>
      _is.ColumnValue(
        table.refreshedAt,
        value,
      );
}

class ExternalEventCacheTable extends _is.Table<int?> {
  ExternalEventCacheTable({super.tableRelation})
    : super(tableName: 'external_event_cache') {
    updateTable = ExternalEventCacheUpdateTable(this);
    venueKey = _is.ColumnString(
      'venueKey',
      this,
    );
    payload = _is.ColumnString(
      'payload',
      this,
    );
    refreshedAt = _is.ColumnDateTime(
      'refreshedAt',
      this,
    );
  }

  late final ExternalEventCacheUpdateTable updateTable;

  late final _is.ColumnString venueKey;

  late final _is.ColumnString payload;

  late final _is.ColumnDateTime refreshedAt;

  @override
  List<_is.Column> get columns => [
    id,
    venueKey,
    payload,
    refreshedAt,
  ];
}

class ExternalEventCacheInclude extends _is.IncludeObject {
  ExternalEventCacheInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ExternalEventCache.t;
}

class ExternalEventCacheIncludeList extends _is.IncludeList {
  ExternalEventCacheIncludeList._({
    _is.WhereExpressionBuilder<ExternalEventCacheTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ExternalEventCache.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ExternalEventCache.t;
}

class ExternalEventCacheRepository {
  const ExternalEventCacheRepository._();

  /// Returns a list of [ExternalEventCache]s matching the given query parameters.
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
  Future<List<ExternalEventCache>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExternalEventCacheTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExternalEventCacheTable>? orderBy,
    _is.OrderByListBuilder<ExternalEventCacheTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ExternalEventCache>(
      where: where?.call(ExternalEventCache.t),
      orderBy: orderBy?.call(ExternalEventCache.t),
      orderByList: orderByList?.call(ExternalEventCache.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ExternalEventCache]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ExternalEventCache.t`.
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
  _ida.Stream<List<ExternalEventCache>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExternalEventCacheTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExternalEventCacheTable>? orderBy,
    _is.OrderByListBuilder<ExternalEventCacheTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ExternalEventCache>(
      where: where?.call(ExternalEventCache.t),
      orderBy: orderBy?.call(ExternalEventCache.t),
      orderByList: orderByList?.call(ExternalEventCache.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ExternalEventCache] matching the given query parameters.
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
  Future<ExternalEventCache?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExternalEventCacheTable>? where,
    int? offset,
    _is.OrderByBuilder<ExternalEventCacheTable>? orderBy,
    _is.OrderByListBuilder<ExternalEventCacheTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ExternalEventCache>(
      where: where?.call(ExternalEventCache.t),
      orderBy: orderBy?.call(ExternalEventCache.t),
      orderByList: orderByList?.call(ExternalEventCache.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ExternalEventCache] by its [id] or null if no such row exists.
  Future<ExternalEventCache?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ExternalEventCache>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ExternalEventCache]s in the list and returns the inserted rows.
  ///
  /// The returned [ExternalEventCache]s will have their `id` fields set.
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
  Future<List<ExternalEventCache>> insert(
    _is.DatabaseSession session,
    List<ExternalEventCache> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ExternalEventCache>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ExternalEventCache] and returns the inserted row.
  ///
  /// The returned [ExternalEventCache] will have its `id` field set.
  Future<ExternalEventCache> insertRow(
    _is.DatabaseSession session,
    ExternalEventCache row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ExternalEventCache>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ExternalEventCache]s in the list and returns the resulting rows.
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
  /// The returned [ExternalEventCache]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExternalEventCache>> upsert(
    _is.DatabaseSession session,
    List<ExternalEventCache> rows, {
    required _is.ColumnSelections<ExternalEventCacheTable> conflictColumns,
    _is.ColumnSelections<ExternalEventCacheTable>? updateColumns,
    _is.WhereExpressionBuilder<ExternalEventCacheTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ExternalEventCache>(
      rows,
      conflictColumns: conflictColumns(ExternalEventCache.t),
      updateColumns: updateColumns?.call(ExternalEventCache.t),
      updateWhere: updateWhere?.call(ExternalEventCache.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ExternalEventCache] and returns the resulting row.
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
  /// The returned [ExternalEventCache] will have its `id` field set.
  Future<ExternalEventCache?> upsertRow(
    _is.DatabaseSession session,
    ExternalEventCache row, {
    required _is.ColumnSelections<ExternalEventCacheTable> conflictColumns,
    _is.ColumnSelections<ExternalEventCacheTable>? updateColumns,
    _is.WhereExpressionBuilder<ExternalEventCacheTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ExternalEventCache>(
      row,
      conflictColumns: conflictColumns(ExternalEventCache.t),
      updateColumns: updateColumns?.call(ExternalEventCache.t),
      updateWhere: updateWhere?.call(ExternalEventCache.t),
      transaction: transaction,
    );
  }

  /// Updates all [ExternalEventCache]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExternalEventCache>> update(
    _is.DatabaseSession session,
    List<ExternalEventCache> rows, {
    _is.ColumnSelections<ExternalEventCacheTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ExternalEventCache>(
      rows,
      columns: columns?.call(ExternalEventCache.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ExternalEventCache]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ExternalEventCache> updateRow(
    _is.DatabaseSession session,
    ExternalEventCache row, {
    _is.ColumnSelections<ExternalEventCacheTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ExternalEventCache>(
      row,
      columns: columns?.call(ExternalEventCache.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ExternalEventCache] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ExternalEventCache?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ExternalEventCacheUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ExternalEventCache>(
      id,
      columnValues: columnValues(ExternalEventCache.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ExternalEventCache]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExternalEventCache>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ExternalEventCacheUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<ExternalEventCacheTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExternalEventCacheTable>? orderBy,
    _is.OrderByListBuilder<ExternalEventCacheTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ExternalEventCache>(
      columnValues: columnValues(ExternalEventCache.t.updateTable),
      where: where(ExternalEventCache.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ExternalEventCache.t),
      orderByList: orderByList?.call(ExternalEventCache.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ExternalEventCache]s in the list and returns the deleted rows.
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
  Future<List<ExternalEventCache>> delete(
    _is.DatabaseSession session,
    List<ExternalEventCache> rows, {
    _is.OrderByBuilder<ExternalEventCacheTable>? orderBy,
    _is.OrderByListBuilder<ExternalEventCacheTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ExternalEventCache>(
      rows,
      orderBy: orderBy?.call(ExternalEventCache.t),
      orderByList: orderByList?.call(ExternalEventCache.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ExternalEventCache].
  Future<ExternalEventCache> deleteRow(
    _is.DatabaseSession session,
    ExternalEventCache row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ExternalEventCache>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExternalEventCache>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ExternalEventCacheTable> where,
    _is.OrderByBuilder<ExternalEventCacheTable>? orderBy,
    _is.OrderByListBuilder<ExternalEventCacheTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ExternalEventCache>(
      where: where(ExternalEventCache.t),
      orderBy: orderBy?.call(ExternalEventCache.t),
      orderByList: orderByList?.call(ExternalEventCache.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExternalEventCacheTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ExternalEventCache>(
      where: where?.call(ExternalEventCache.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ExternalEventCache] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ExternalEventCacheTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ExternalEventCache>(
      where: where(ExternalEventCache.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
