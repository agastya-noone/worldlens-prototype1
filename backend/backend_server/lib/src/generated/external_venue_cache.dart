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

abstract class ExternalVenueCache
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ExternalVenueCache._({
    this.id,
    required this.queryKey,
    required this.venueKey,
    required this.provider,
    this.externalId,
    required this.refreshedAt,
  });

  factory ExternalVenueCache({
    int? id,
    required String queryKey,
    required String venueKey,
    required String provider,
    String? externalId,
    required DateTime refreshedAt,
  }) = _ExternalVenueCacheImpl;

  factory ExternalVenueCache.fromJson(Map<String, dynamic> jsonSerialization) {
    return ExternalVenueCache(
      id: jsonSerialization['id'] as int?,
      queryKey: jsonSerialization['queryKey'] as String,
      venueKey: jsonSerialization['venueKey'] as String,
      provider: jsonSerialization['provider'] as String,
      externalId: jsonSerialization['externalId'] as String?,
      refreshedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['refreshedAt'],
      ),
    );
  }

  static final t = ExternalVenueCacheTable();

  static const db = ExternalVenueCacheRepository._();

  @override
  int? id;

  String queryKey;

  String venueKey;

  String provider;

  String? externalId;

  DateTime refreshedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ExternalVenueCache]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ExternalVenueCache copyWith({
    int? id,
    String? queryKey,
    String? venueKey,
    String? provider,
    String? externalId,
    DateTime? refreshedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ExternalVenueCache',
      if (id != null) 'id': id,
      'queryKey': queryKey,
      'venueKey': venueKey,
      'provider': provider,
      if (externalId != null) 'externalId': externalId,
      'refreshedAt': refreshedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ExternalVenueCache',
      if (id != null) 'id': id,
      'queryKey': queryKey,
      'venueKey': venueKey,
      'provider': provider,
      if (externalId != null) 'externalId': externalId,
      'refreshedAt': refreshedAt.toJson(),
    };
  }

  static ExternalVenueCacheInclude include() {
    return ExternalVenueCacheInclude._();
  }

  static ExternalVenueCacheIncludeList includeList({
    _is.WhereExpressionBuilder<ExternalVenueCacheTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExternalVenueCacheTable>? orderBy,
    _is.OrderByListBuilder<ExternalVenueCacheTable>? orderByList,
    ExternalVenueCacheInclude? include,
  }) {
    return ExternalVenueCacheIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ExternalVenueCache.t),
      orderByList: orderByList?.call(ExternalVenueCache.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExternalVenueCacheImpl extends ExternalVenueCache {
  _ExternalVenueCacheImpl({
    int? id,
    required String queryKey,
    required String venueKey,
    required String provider,
    String? externalId,
    required DateTime refreshedAt,
  }) : super._(
         id: id,
         queryKey: queryKey,
         venueKey: venueKey,
         provider: provider,
         externalId: externalId,
         refreshedAt: refreshedAt,
       );

  /// Returns a shallow copy of this [ExternalVenueCache]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ExternalVenueCache copyWith({
    Object? id = _Undefined,
    String? queryKey,
    String? venueKey,
    String? provider,
    Object? externalId = _Undefined,
    DateTime? refreshedAt,
  }) {
    return ExternalVenueCache(
      id: id is int? ? id : this.id,
      queryKey: queryKey ?? this.queryKey,
      venueKey: venueKey ?? this.venueKey,
      provider: provider ?? this.provider,
      externalId: externalId is String? ? externalId : this.externalId,
      refreshedAt: refreshedAt ?? this.refreshedAt,
    );
  }
}

class ExternalVenueCacheUpdateTable
    extends _is.UpdateTable<ExternalVenueCacheTable> {
  ExternalVenueCacheUpdateTable(super.table);

  _is.ColumnValue<String, String> queryKey(String value) => _is.ColumnValue(
    table.queryKey,
    value,
  );

  _is.ColumnValue<String, String> venueKey(String value) => _is.ColumnValue(
    table.venueKey,
    value,
  );

  _is.ColumnValue<String, String> provider(String value) => _is.ColumnValue(
    table.provider,
    value,
  );

  _is.ColumnValue<String, String> externalId(String? value) => _is.ColumnValue(
    table.externalId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> refreshedAt(DateTime value) =>
      _is.ColumnValue(
        table.refreshedAt,
        value,
      );
}

class ExternalVenueCacheTable extends _is.Table<int?> {
  ExternalVenueCacheTable({super.tableRelation})
    : super(tableName: 'external_venue_cache') {
    updateTable = ExternalVenueCacheUpdateTable(this);
    queryKey = _is.ColumnString(
      'queryKey',
      this,
    );
    venueKey = _is.ColumnString(
      'venueKey',
      this,
    );
    provider = _is.ColumnString(
      'provider',
      this,
    );
    externalId = _is.ColumnString(
      'externalId',
      this,
    );
    refreshedAt = _is.ColumnDateTime(
      'refreshedAt',
      this,
    );
  }

  late final ExternalVenueCacheUpdateTable updateTable;

  late final _is.ColumnString queryKey;

  late final _is.ColumnString venueKey;

  late final _is.ColumnString provider;

  late final _is.ColumnString externalId;

  late final _is.ColumnDateTime refreshedAt;

  @override
  List<_is.Column> get columns => [
    id,
    queryKey,
    venueKey,
    provider,
    externalId,
    refreshedAt,
  ];
}

class ExternalVenueCacheInclude extends _is.IncludeObject {
  ExternalVenueCacheInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ExternalVenueCache.t;
}

class ExternalVenueCacheIncludeList extends _is.IncludeList {
  ExternalVenueCacheIncludeList._({
    _is.WhereExpressionBuilder<ExternalVenueCacheTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ExternalVenueCache.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ExternalVenueCache.t;
}

class ExternalVenueCacheRepository {
  const ExternalVenueCacheRepository._();

  /// Returns a list of [ExternalVenueCache]s matching the given query parameters.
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
  Future<List<ExternalVenueCache>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExternalVenueCacheTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExternalVenueCacheTable>? orderBy,
    _is.OrderByListBuilder<ExternalVenueCacheTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ExternalVenueCache>(
      where: where?.call(ExternalVenueCache.t),
      orderBy: orderBy?.call(ExternalVenueCache.t),
      orderByList: orderByList?.call(ExternalVenueCache.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ExternalVenueCache]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ExternalVenueCache.t`.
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
  _ida.Stream<List<ExternalVenueCache>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExternalVenueCacheTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExternalVenueCacheTable>? orderBy,
    _is.OrderByListBuilder<ExternalVenueCacheTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ExternalVenueCache>(
      where: where?.call(ExternalVenueCache.t),
      orderBy: orderBy?.call(ExternalVenueCache.t),
      orderByList: orderByList?.call(ExternalVenueCache.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ExternalVenueCache] matching the given query parameters.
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
  Future<ExternalVenueCache?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExternalVenueCacheTable>? where,
    int? offset,
    _is.OrderByBuilder<ExternalVenueCacheTable>? orderBy,
    _is.OrderByListBuilder<ExternalVenueCacheTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ExternalVenueCache>(
      where: where?.call(ExternalVenueCache.t),
      orderBy: orderBy?.call(ExternalVenueCache.t),
      orderByList: orderByList?.call(ExternalVenueCache.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ExternalVenueCache] by its [id] or null if no such row exists.
  Future<ExternalVenueCache?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ExternalVenueCache>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ExternalVenueCache]s in the list and returns the inserted rows.
  ///
  /// The returned [ExternalVenueCache]s will have their `id` fields set.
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
  Future<List<ExternalVenueCache>> insert(
    _is.DatabaseSession session,
    List<ExternalVenueCache> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ExternalVenueCache>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ExternalVenueCache] and returns the inserted row.
  ///
  /// The returned [ExternalVenueCache] will have its `id` field set.
  Future<ExternalVenueCache> insertRow(
    _is.DatabaseSession session,
    ExternalVenueCache row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ExternalVenueCache>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ExternalVenueCache]s in the list and returns the resulting rows.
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
  /// The returned [ExternalVenueCache]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExternalVenueCache>> upsert(
    _is.DatabaseSession session,
    List<ExternalVenueCache> rows, {
    required _is.ColumnSelections<ExternalVenueCacheTable> conflictColumns,
    _is.ColumnSelections<ExternalVenueCacheTable>? updateColumns,
    _is.WhereExpressionBuilder<ExternalVenueCacheTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ExternalVenueCache>(
      rows,
      conflictColumns: conflictColumns(ExternalVenueCache.t),
      updateColumns: updateColumns?.call(ExternalVenueCache.t),
      updateWhere: updateWhere?.call(ExternalVenueCache.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ExternalVenueCache] and returns the resulting row.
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
  /// The returned [ExternalVenueCache] will have its `id` field set.
  Future<ExternalVenueCache?> upsertRow(
    _is.DatabaseSession session,
    ExternalVenueCache row, {
    required _is.ColumnSelections<ExternalVenueCacheTable> conflictColumns,
    _is.ColumnSelections<ExternalVenueCacheTable>? updateColumns,
    _is.WhereExpressionBuilder<ExternalVenueCacheTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ExternalVenueCache>(
      row,
      conflictColumns: conflictColumns(ExternalVenueCache.t),
      updateColumns: updateColumns?.call(ExternalVenueCache.t),
      updateWhere: updateWhere?.call(ExternalVenueCache.t),
      transaction: transaction,
    );
  }

  /// Updates all [ExternalVenueCache]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExternalVenueCache>> update(
    _is.DatabaseSession session,
    List<ExternalVenueCache> rows, {
    _is.ColumnSelections<ExternalVenueCacheTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ExternalVenueCache>(
      rows,
      columns: columns?.call(ExternalVenueCache.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ExternalVenueCache]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ExternalVenueCache> updateRow(
    _is.DatabaseSession session,
    ExternalVenueCache row, {
    _is.ColumnSelections<ExternalVenueCacheTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ExternalVenueCache>(
      row,
      columns: columns?.call(ExternalVenueCache.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ExternalVenueCache] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ExternalVenueCache?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ExternalVenueCacheUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ExternalVenueCache>(
      id,
      columnValues: columnValues(ExternalVenueCache.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ExternalVenueCache]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExternalVenueCache>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ExternalVenueCacheUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<ExternalVenueCacheTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExternalVenueCacheTable>? orderBy,
    _is.OrderByListBuilder<ExternalVenueCacheTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ExternalVenueCache>(
      columnValues: columnValues(ExternalVenueCache.t.updateTable),
      where: where(ExternalVenueCache.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ExternalVenueCache.t),
      orderByList: orderByList?.call(ExternalVenueCache.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ExternalVenueCache]s in the list and returns the deleted rows.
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
  Future<List<ExternalVenueCache>> delete(
    _is.DatabaseSession session,
    List<ExternalVenueCache> rows, {
    _is.OrderByBuilder<ExternalVenueCacheTable>? orderBy,
    _is.OrderByListBuilder<ExternalVenueCacheTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ExternalVenueCache>(
      rows,
      orderBy: orderBy?.call(ExternalVenueCache.t),
      orderByList: orderByList?.call(ExternalVenueCache.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ExternalVenueCache].
  Future<ExternalVenueCache> deleteRow(
    _is.DatabaseSession session,
    ExternalVenueCache row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ExternalVenueCache>(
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
  Future<List<ExternalVenueCache>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ExternalVenueCacheTable> where,
    _is.OrderByBuilder<ExternalVenueCacheTable>? orderBy,
    _is.OrderByListBuilder<ExternalVenueCacheTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ExternalVenueCache>(
      where: where(ExternalVenueCache.t),
      orderBy: orderBy?.call(ExternalVenueCache.t),
      orderByList: orderByList?.call(ExternalVenueCache.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExternalVenueCacheTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ExternalVenueCache>(
      where: where?.call(ExternalVenueCache.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ExternalVenueCache] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ExternalVenueCacheTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ExternalVenueCache>(
      where: where(ExternalVenueCache.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
