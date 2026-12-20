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

abstract class VenueReview
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  VenueReview._({
    this.id,
    required this.venueKey,
    required this.reviewerName,
    required this.rating,
    required this.reviewText,
    required this.clientSubmissionId,
    required this.createdAt,
  });

  factory VenueReview({
    int? id,
    required String venueKey,
    required String reviewerName,
    required int rating,
    required String reviewText,
    required String clientSubmissionId,
    required DateTime createdAt,
  }) = _VenueReviewImpl;

  factory VenueReview.fromJson(Map<String, dynamic> jsonSerialization) {
    return VenueReview(
      id: jsonSerialization['id'] as int?,
      venueKey: jsonSerialization['venueKey'] as String,
      reviewerName: jsonSerialization['reviewerName'] as String,
      rating: jsonSerialization['rating'] as int,
      reviewText: jsonSerialization['reviewText'] as String,
      clientSubmissionId: jsonSerialization['clientSubmissionId'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = VenueReviewTable();

  static const db = VenueReviewRepository._();

  @override
  int? id;

  String venueKey;

  String reviewerName;

  int rating;

  String reviewText;

  String clientSubmissionId;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [VenueReview]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  VenueReview copyWith({
    int? id,
    String? venueKey,
    String? reviewerName,
    int? rating,
    String? reviewText,
    String? clientSubmissionId,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VenueReview',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      'reviewerName': reviewerName,
      'rating': rating,
      'reviewText': reviewText,
      'clientSubmissionId': clientSubmissionId,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VenueReview',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      'reviewerName': reviewerName,
      'rating': rating,
      'reviewText': reviewText,
      'clientSubmissionId': clientSubmissionId,
      'createdAt': createdAt.toJson(),
    };
  }

  static VenueReviewInclude include() {
    return VenueReviewInclude._();
  }

  static VenueReviewIncludeList includeList({
    _is.WhereExpressionBuilder<VenueReviewTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<VenueReviewTable>? orderBy,
    _is.OrderByListBuilder<VenueReviewTable>? orderByList,
    VenueReviewInclude? include,
  }) {
    return VenueReviewIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(VenueReview.t),
      orderByList: orderByList?.call(VenueReview.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VenueReviewImpl extends VenueReview {
  _VenueReviewImpl({
    int? id,
    required String venueKey,
    required String reviewerName,
    required int rating,
    required String reviewText,
    required String clientSubmissionId,
    required DateTime createdAt,
  }) : super._(
         id: id,
         venueKey: venueKey,
         reviewerName: reviewerName,
         rating: rating,
         reviewText: reviewText,
         clientSubmissionId: clientSubmissionId,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [VenueReview]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  VenueReview copyWith({
    Object? id = _Undefined,
    String? venueKey,
    String? reviewerName,
    int? rating,
    String? reviewText,
    String? clientSubmissionId,
    DateTime? createdAt,
  }) {
    return VenueReview(
      id: id is int? ? id : this.id,
      venueKey: venueKey ?? this.venueKey,
      reviewerName: reviewerName ?? this.reviewerName,
      rating: rating ?? this.rating,
      reviewText: reviewText ?? this.reviewText,
      clientSubmissionId: clientSubmissionId ?? this.clientSubmissionId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class VenueReviewUpdateTable extends _is.UpdateTable<VenueReviewTable> {
  VenueReviewUpdateTable(super.table);

  _is.ColumnValue<String, String> venueKey(String value) => _is.ColumnValue(
    table.venueKey,
    value,
  );

  _is.ColumnValue<String, String> reviewerName(String value) => _is.ColumnValue(
    table.reviewerName,
    value,
  );

  _is.ColumnValue<int, int> rating(int value) => _is.ColumnValue(
    table.rating,
    value,
  );

  _is.ColumnValue<String, String> reviewText(String value) => _is.ColumnValue(
    table.reviewText,
    value,
  );

  _is.ColumnValue<String, String> clientSubmissionId(String value) =>
      _is.ColumnValue(
        table.clientSubmissionId,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class VenueReviewTable extends _is.Table<int?> {
  VenueReviewTable({super.tableRelation}) : super(tableName: 'venue_review') {
    updateTable = VenueReviewUpdateTable(this);
    venueKey = _is.ColumnString(
      'venueKey',
      this,
    );
    reviewerName = _is.ColumnString(
      'reviewerName',
      this,
    );
    rating = _is.ColumnInt(
      'rating',
      this,
    );
    reviewText = _is.ColumnString(
      'reviewText',
      this,
    );
    clientSubmissionId = _is.ColumnString(
      'clientSubmissionId',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final VenueReviewUpdateTable updateTable;

  late final _is.ColumnString venueKey;

  late final _is.ColumnString reviewerName;

  late final _is.ColumnInt rating;

  late final _is.ColumnString reviewText;

  late final _is.ColumnString clientSubmissionId;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    venueKey,
    reviewerName,
    rating,
    reviewText,
    clientSubmissionId,
    createdAt,
  ];
}

class VenueReviewInclude extends _is.IncludeObject {
  VenueReviewInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => VenueReview.t;
}

class VenueReviewIncludeList extends _is.IncludeList {
  VenueReviewIncludeList._({
    _is.WhereExpressionBuilder<VenueReviewTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(VenueReview.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => VenueReview.t;
}

class VenueReviewRepository {
  const VenueReviewRepository._();

  /// Returns a list of [VenueReview]s matching the given query parameters.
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
  Future<List<VenueReview>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<VenueReviewTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<VenueReviewTable>? orderBy,
    _is.OrderByListBuilder<VenueReviewTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<VenueReview>(
      where: where?.call(VenueReview.t),
      orderBy: orderBy?.call(VenueReview.t),
      orderByList: orderByList?.call(VenueReview.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [VenueReview]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `VenueReview.t`.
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
  _ida.Stream<List<VenueReview>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<VenueReviewTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<VenueReviewTable>? orderBy,
    _is.OrderByListBuilder<VenueReviewTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<VenueReview>(
      where: where?.call(VenueReview.t),
      orderBy: orderBy?.call(VenueReview.t),
      orderByList: orderByList?.call(VenueReview.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [VenueReview] matching the given query parameters.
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
  Future<VenueReview?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<VenueReviewTable>? where,
    int? offset,
    _is.OrderByBuilder<VenueReviewTable>? orderBy,
    _is.OrderByListBuilder<VenueReviewTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<VenueReview>(
      where: where?.call(VenueReview.t),
      orderBy: orderBy?.call(VenueReview.t),
      orderByList: orderByList?.call(VenueReview.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [VenueReview] by its [id] or null if no such row exists.
  Future<VenueReview?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<VenueReview>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [VenueReview]s in the list and returns the inserted rows.
  ///
  /// The returned [VenueReview]s will have their `id` fields set.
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
  Future<List<VenueReview>> insert(
    _is.DatabaseSession session,
    List<VenueReview> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<VenueReview>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [VenueReview] and returns the inserted row.
  ///
  /// The returned [VenueReview] will have its `id` field set.
  Future<VenueReview> insertRow(
    _is.DatabaseSession session,
    VenueReview row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<VenueReview>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [VenueReview]s in the list and returns the resulting rows.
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
  /// The returned [VenueReview]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<VenueReview>> upsert(
    _is.DatabaseSession session,
    List<VenueReview> rows, {
    required _is.ColumnSelections<VenueReviewTable> conflictColumns,
    _is.ColumnSelections<VenueReviewTable>? updateColumns,
    _is.WhereExpressionBuilder<VenueReviewTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<VenueReview>(
      rows,
      conflictColumns: conflictColumns(VenueReview.t),
      updateColumns: updateColumns?.call(VenueReview.t),
      updateWhere: updateWhere?.call(VenueReview.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [VenueReview] and returns the resulting row.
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
  /// The returned [VenueReview] will have its `id` field set.
  Future<VenueReview?> upsertRow(
    _is.DatabaseSession session,
    VenueReview row, {
    required _is.ColumnSelections<VenueReviewTable> conflictColumns,
    _is.ColumnSelections<VenueReviewTable>? updateColumns,
    _is.WhereExpressionBuilder<VenueReviewTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<VenueReview>(
      row,
      conflictColumns: conflictColumns(VenueReview.t),
      updateColumns: updateColumns?.call(VenueReview.t),
      updateWhere: updateWhere?.call(VenueReview.t),
      transaction: transaction,
    );
  }

  /// Updates all [VenueReview]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<VenueReview>> update(
    _is.DatabaseSession session,
    List<VenueReview> rows, {
    _is.ColumnSelections<VenueReviewTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<VenueReview>(
      rows,
      columns: columns?.call(VenueReview.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [VenueReview]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<VenueReview> updateRow(
    _is.DatabaseSession session,
    VenueReview row, {
    _is.ColumnSelections<VenueReviewTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<VenueReview>(
      row,
      columns: columns?.call(VenueReview.t),
      transaction: transaction,
    );
  }

  /// Updates a single [VenueReview] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<VenueReview?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<VenueReviewUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<VenueReview>(
      id,
      columnValues: columnValues(VenueReview.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [VenueReview]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<VenueReview>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<VenueReviewUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<VenueReviewTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<VenueReviewTable>? orderBy,
    _is.OrderByListBuilder<VenueReviewTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<VenueReview>(
      columnValues: columnValues(VenueReview.t.updateTable),
      where: where(VenueReview.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(VenueReview.t),
      orderByList: orderByList?.call(VenueReview.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [VenueReview]s in the list and returns the deleted rows.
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
  Future<List<VenueReview>> delete(
    _is.DatabaseSession session,
    List<VenueReview> rows, {
    _is.OrderByBuilder<VenueReviewTable>? orderBy,
    _is.OrderByListBuilder<VenueReviewTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<VenueReview>(
      rows,
      orderBy: orderBy?.call(VenueReview.t),
      orderByList: orderByList?.call(VenueReview.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [VenueReview].
  Future<VenueReview> deleteRow(
    _is.DatabaseSession session,
    VenueReview row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<VenueReview>(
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
  Future<List<VenueReview>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<VenueReviewTable> where,
    _is.OrderByBuilder<VenueReviewTable>? orderBy,
    _is.OrderByListBuilder<VenueReviewTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<VenueReview>(
      where: where(VenueReview.t),
      orderBy: orderBy?.call(VenueReview.t),
      orderByList: orderByList?.call(VenueReview.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<VenueReviewTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<VenueReview>(
      where: where?.call(VenueReview.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [VenueReview] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<VenueReviewTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<VenueReview>(
      where: where(VenueReview.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
