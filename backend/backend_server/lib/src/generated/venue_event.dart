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

abstract class VenueEvent
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  VenueEvent._({
    this.id,
    required this.venueKey,
    this.identityKey,
    required this.sourceType,
    required this.hasVerifiedDate,
    required this.title,
    required this.description,
    required this.startAt,
    required this.endAt,
    this.sourceUrl,
    this.registrationUrl,
    required this.isVerified,
    required this.createdAt,
  });

  factory VenueEvent({
    int? id,
    required String venueKey,
    String? identityKey,
    required String sourceType,
    required bool hasVerifiedDate,
    required String title,
    required String description,
    required DateTime startAt,
    required DateTime endAt,
    String? sourceUrl,
    String? registrationUrl,
    required bool isVerified,
    required DateTime createdAt,
  }) = _VenueEventImpl;

  factory VenueEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return VenueEvent(
      id: jsonSerialization['id'] as int?,
      venueKey: jsonSerialization['venueKey'] as String,
      identityKey: jsonSerialization['identityKey'] as String?,
      sourceType: jsonSerialization['sourceType'] as String,
      hasVerifiedDate: _is.BoolJsonExtension.fromJson(
        jsonSerialization['hasVerifiedDate'],
      ),
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      startAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['startAt']),
      endAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['endAt']),
      sourceUrl: jsonSerialization['sourceUrl'] as String?,
      registrationUrl: jsonSerialization['registrationUrl'] as String?,
      isVerified: _is.BoolJsonExtension.fromJson(
        jsonSerialization['isVerified'],
      ),
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = VenueEventTable();

  static const db = VenueEventRepository._();

  @override
  int? id;

  String venueKey;

  String? identityKey;

  String sourceType;

  bool hasVerifiedDate;

  String title;

  String description;

  DateTime startAt;

  DateTime endAt;

  String? sourceUrl;

  String? registrationUrl;

  bool isVerified;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [VenueEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  VenueEvent copyWith({
    int? id,
    String? venueKey,
    String? identityKey,
    String? sourceType,
    bool? hasVerifiedDate,
    String? title,
    String? description,
    DateTime? startAt,
    DateTime? endAt,
    String? sourceUrl,
    String? registrationUrl,
    bool? isVerified,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VenueEvent',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      if (identityKey != null) 'identityKey': identityKey,
      'sourceType': sourceType,
      'hasVerifiedDate': hasVerifiedDate,
      'title': title,
      'description': description,
      'startAt': startAt.toJson(),
      'endAt': endAt.toJson(),
      if (sourceUrl != null) 'sourceUrl': sourceUrl,
      if (registrationUrl != null) 'registrationUrl': registrationUrl,
      'isVerified': isVerified,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VenueEvent',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      if (identityKey != null) 'identityKey': identityKey,
      'sourceType': sourceType,
      'hasVerifiedDate': hasVerifiedDate,
      'title': title,
      'description': description,
      'startAt': startAt.toJson(),
      'endAt': endAt.toJson(),
      if (sourceUrl != null) 'sourceUrl': sourceUrl,
      if (registrationUrl != null) 'registrationUrl': registrationUrl,
      'isVerified': isVerified,
      'createdAt': createdAt.toJson(),
    };
  }

  static VenueEventInclude include() {
    return VenueEventInclude._();
  }

  static VenueEventIncludeList includeList({
    _is.WhereExpressionBuilder<VenueEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<VenueEventTable>? orderBy,
    _is.OrderByListBuilder<VenueEventTable>? orderByList,
    VenueEventInclude? include,
  }) {
    return VenueEventIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(VenueEvent.t),
      orderByList: orderByList?.call(VenueEvent.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VenueEventImpl extends VenueEvent {
  _VenueEventImpl({
    int? id,
    required String venueKey,
    String? identityKey,
    required String sourceType,
    required bool hasVerifiedDate,
    required String title,
    required String description,
    required DateTime startAt,
    required DateTime endAt,
    String? sourceUrl,
    String? registrationUrl,
    required bool isVerified,
    required DateTime createdAt,
  }) : super._(
         id: id,
         venueKey: venueKey,
         identityKey: identityKey,
         sourceType: sourceType,
         hasVerifiedDate: hasVerifiedDate,
         title: title,
         description: description,
         startAt: startAt,
         endAt: endAt,
         sourceUrl: sourceUrl,
         registrationUrl: registrationUrl,
         isVerified: isVerified,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [VenueEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  VenueEvent copyWith({
    Object? id = _Undefined,
    String? venueKey,
    Object? identityKey = _Undefined,
    String? sourceType,
    bool? hasVerifiedDate,
    String? title,
    String? description,
    DateTime? startAt,
    DateTime? endAt,
    Object? sourceUrl = _Undefined,
    Object? registrationUrl = _Undefined,
    bool? isVerified,
    DateTime? createdAt,
  }) {
    return VenueEvent(
      id: id is int? ? id : this.id,
      venueKey: venueKey ?? this.venueKey,
      identityKey: identityKey is String? ? identityKey : this.identityKey,
      sourceType: sourceType ?? this.sourceType,
      hasVerifiedDate: hasVerifiedDate ?? this.hasVerifiedDate,
      title: title ?? this.title,
      description: description ?? this.description,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      sourceUrl: sourceUrl is String? ? sourceUrl : this.sourceUrl,
      registrationUrl: registrationUrl is String?
          ? registrationUrl
          : this.registrationUrl,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class VenueEventUpdateTable extends _is.UpdateTable<VenueEventTable> {
  VenueEventUpdateTable(super.table);

  _is.ColumnValue<String, String> venueKey(String value) => _is.ColumnValue(
    table.venueKey,
    value,
  );

  _is.ColumnValue<String, String> identityKey(String? value) => _is.ColumnValue(
    table.identityKey,
    value,
  );

  _is.ColumnValue<String, String> sourceType(String value) => _is.ColumnValue(
    table.sourceType,
    value,
  );

  _is.ColumnValue<bool, bool> hasVerifiedDate(bool value) => _is.ColumnValue(
    table.hasVerifiedDate,
    value,
  );

  _is.ColumnValue<String, String> title(String value) => _is.ColumnValue(
    table.title,
    value,
  );

  _is.ColumnValue<String, String> description(String value) => _is.ColumnValue(
    table.description,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> startAt(DateTime value) =>
      _is.ColumnValue(
        table.startAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> endAt(DateTime value) => _is.ColumnValue(
    table.endAt,
    value,
  );

  _is.ColumnValue<String, String> sourceUrl(String? value) => _is.ColumnValue(
    table.sourceUrl,
    value,
  );

  _is.ColumnValue<String, String> registrationUrl(String? value) =>
      _is.ColumnValue(
        table.registrationUrl,
        value,
      );

  _is.ColumnValue<bool, bool> isVerified(bool value) => _is.ColumnValue(
    table.isVerified,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class VenueEventTable extends _is.Table<int?> {
  VenueEventTable({super.tableRelation}) : super(tableName: 'venue_event') {
    updateTable = VenueEventUpdateTable(this);
    venueKey = _is.ColumnString(
      'venueKey',
      this,
    );
    identityKey = _is.ColumnString(
      'identityKey',
      this,
    );
    sourceType = _is.ColumnString(
      'sourceType',
      this,
    );
    hasVerifiedDate = _is.ColumnBool(
      'hasVerifiedDate',
      this,
    );
    title = _is.ColumnString(
      'title',
      this,
    );
    description = _is.ColumnString(
      'description',
      this,
    );
    startAt = _is.ColumnDateTime(
      'startAt',
      this,
    );
    endAt = _is.ColumnDateTime(
      'endAt',
      this,
    );
    sourceUrl = _is.ColumnString(
      'sourceUrl',
      this,
    );
    registrationUrl = _is.ColumnString(
      'registrationUrl',
      this,
    );
    isVerified = _is.ColumnBool(
      'isVerified',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final VenueEventUpdateTable updateTable;

  late final _is.ColumnString venueKey;

  late final _is.ColumnString identityKey;

  late final _is.ColumnString sourceType;

  late final _is.ColumnBool hasVerifiedDate;

  late final _is.ColumnString title;

  late final _is.ColumnString description;

  late final _is.ColumnDateTime startAt;

  late final _is.ColumnDateTime endAt;

  late final _is.ColumnString sourceUrl;

  late final _is.ColumnString registrationUrl;

  late final _is.ColumnBool isVerified;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    venueKey,
    identityKey,
    sourceType,
    hasVerifiedDate,
    title,
    description,
    startAt,
    endAt,
    sourceUrl,
    registrationUrl,
    isVerified,
    createdAt,
  ];
}

class VenueEventInclude extends _is.IncludeObject {
  VenueEventInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => VenueEvent.t;
}

class VenueEventIncludeList extends _is.IncludeList {
  VenueEventIncludeList._({
    _is.WhereExpressionBuilder<VenueEventTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(VenueEvent.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => VenueEvent.t;
}

class VenueEventRepository {
  const VenueEventRepository._();

  /// Returns a list of [VenueEvent]s matching the given query parameters.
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
  Future<List<VenueEvent>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<VenueEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<VenueEventTable>? orderBy,
    _is.OrderByListBuilder<VenueEventTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<VenueEvent>(
      where: where?.call(VenueEvent.t),
      orderBy: orderBy?.call(VenueEvent.t),
      orderByList: orderByList?.call(VenueEvent.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [VenueEvent]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `VenueEvent.t`.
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
  _ida.Stream<List<VenueEvent>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<VenueEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<VenueEventTable>? orderBy,
    _is.OrderByListBuilder<VenueEventTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<VenueEvent>(
      where: where?.call(VenueEvent.t),
      orderBy: orderBy?.call(VenueEvent.t),
      orderByList: orderByList?.call(VenueEvent.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [VenueEvent] matching the given query parameters.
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
  Future<VenueEvent?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<VenueEventTable>? where,
    int? offset,
    _is.OrderByBuilder<VenueEventTable>? orderBy,
    _is.OrderByListBuilder<VenueEventTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<VenueEvent>(
      where: where?.call(VenueEvent.t),
      orderBy: orderBy?.call(VenueEvent.t),
      orderByList: orderByList?.call(VenueEvent.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [VenueEvent] by its [id] or null if no such row exists.
  Future<VenueEvent?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<VenueEvent>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [VenueEvent]s in the list and returns the inserted rows.
  ///
  /// The returned [VenueEvent]s will have their `id` fields set.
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
  Future<List<VenueEvent>> insert(
    _is.DatabaseSession session,
    List<VenueEvent> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<VenueEvent>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [VenueEvent] and returns the inserted row.
  ///
  /// The returned [VenueEvent] will have its `id` field set.
  Future<VenueEvent> insertRow(
    _is.DatabaseSession session,
    VenueEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<VenueEvent>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [VenueEvent]s in the list and returns the resulting rows.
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
  /// The returned [VenueEvent]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<VenueEvent>> upsert(
    _is.DatabaseSession session,
    List<VenueEvent> rows, {
    required _is.ColumnSelections<VenueEventTable> conflictColumns,
    _is.ColumnSelections<VenueEventTable>? updateColumns,
    _is.WhereExpressionBuilder<VenueEventTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<VenueEvent>(
      rows,
      conflictColumns: conflictColumns(VenueEvent.t),
      updateColumns: updateColumns?.call(VenueEvent.t),
      updateWhere: updateWhere?.call(VenueEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [VenueEvent] and returns the resulting row.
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
  /// The returned [VenueEvent] will have its `id` field set.
  Future<VenueEvent?> upsertRow(
    _is.DatabaseSession session,
    VenueEvent row, {
    required _is.ColumnSelections<VenueEventTable> conflictColumns,
    _is.ColumnSelections<VenueEventTable>? updateColumns,
    _is.WhereExpressionBuilder<VenueEventTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<VenueEvent>(
      row,
      conflictColumns: conflictColumns(VenueEvent.t),
      updateColumns: updateColumns?.call(VenueEvent.t),
      updateWhere: updateWhere?.call(VenueEvent.t),
      transaction: transaction,
    );
  }

  /// Updates all [VenueEvent]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<VenueEvent>> update(
    _is.DatabaseSession session,
    List<VenueEvent> rows, {
    _is.ColumnSelections<VenueEventTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<VenueEvent>(
      rows,
      columns: columns?.call(VenueEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [VenueEvent]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<VenueEvent> updateRow(
    _is.DatabaseSession session,
    VenueEvent row, {
    _is.ColumnSelections<VenueEventTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<VenueEvent>(
      row,
      columns: columns?.call(VenueEvent.t),
      transaction: transaction,
    );
  }

  /// Updates a single [VenueEvent] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<VenueEvent?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<VenueEventUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<VenueEvent>(
      id,
      columnValues: columnValues(VenueEvent.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [VenueEvent]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<VenueEvent>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<VenueEventUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<VenueEventTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<VenueEventTable>? orderBy,
    _is.OrderByListBuilder<VenueEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<VenueEvent>(
      columnValues: columnValues(VenueEvent.t.updateTable),
      where: where(VenueEvent.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(VenueEvent.t),
      orderByList: orderByList?.call(VenueEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [VenueEvent]s in the list and returns the deleted rows.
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
  Future<List<VenueEvent>> delete(
    _is.DatabaseSession session,
    List<VenueEvent> rows, {
    _is.OrderByBuilder<VenueEventTable>? orderBy,
    _is.OrderByListBuilder<VenueEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<VenueEvent>(
      rows,
      orderBy: orderBy?.call(VenueEvent.t),
      orderByList: orderByList?.call(VenueEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [VenueEvent].
  Future<VenueEvent> deleteRow(
    _is.DatabaseSession session,
    VenueEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<VenueEvent>(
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
  Future<List<VenueEvent>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<VenueEventTable> where,
    _is.OrderByBuilder<VenueEventTable>? orderBy,
    _is.OrderByListBuilder<VenueEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<VenueEvent>(
      where: where(VenueEvent.t),
      orderBy: orderBy?.call(VenueEvent.t),
      orderByList: orderByList?.call(VenueEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<VenueEventTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<VenueEvent>(
      where: where?.call(VenueEvent.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [VenueEvent] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<VenueEventTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<VenueEvent>(
      where: where(VenueEvent.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
