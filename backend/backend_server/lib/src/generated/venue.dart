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
import 'package:backend_server/src/generated/protocol.dart' as _ij04tvhs;
import 'package:serverpod/serverpod.dart' as _is;

abstract class Venue implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Venue._({
    this.id,
    required this.venueKey,
    required this.canonicalName,
    required this.aliases,
    required this.category,
    this.address,
    required this.latitude,
    required this.longitude,
    this.website,
    this.description,
    required this.isVerified,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Venue({
    int? id,
    required String venueKey,
    required String canonicalName,
    required List<String> aliases,
    required String category,
    String? address,
    required double latitude,
    required double longitude,
    String? website,
    String? description,
    required bool isVerified,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _VenueImpl;

  factory Venue.fromJson(Map<String, dynamic> jsonSerialization) {
    return Venue(
      id: jsonSerialization['id'] as int?,
      venueKey: jsonSerialization['venueKey'] as String,
      canonicalName: jsonSerialization['canonicalName'] as String,
      aliases: _ij04tvhs.Protocol().deserialize<List<String>>(
        jsonSerialization['aliases'],
      ),
      category: jsonSerialization['category'] as String,
      address: jsonSerialization['address'] as String?,
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      website: jsonSerialization['website'] as String?,
      description: jsonSerialization['description'] as String?,
      isVerified: _is.BoolJsonExtension.fromJson(
        jsonSerialization['isVerified'],
      ),
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  static final t = VenueTable();

  static const db = VenueRepository._();

  @override
  int? id;

  String venueKey;

  String canonicalName;

  List<String> aliases;

  String category;

  String? address;

  double latitude;

  double longitude;

  String? website;

  String? description;

  bool isVerified;

  DateTime createdAt;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Venue]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Venue copyWith({
    int? id,
    String? venueKey,
    String? canonicalName,
    List<String>? aliases,
    String? category,
    String? address,
    double? latitude,
    double? longitude,
    String? website,
    String? description,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Venue',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      'canonicalName': canonicalName,
      'aliases': aliases.toJson(),
      'category': category,
      if (address != null) 'address': address,
      'latitude': latitude,
      'longitude': longitude,
      if (website != null) 'website': website,
      if (description != null) 'description': description,
      'isVerified': isVerified,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Venue',
      if (id != null) 'id': id,
      'venueKey': venueKey,
      'canonicalName': canonicalName,
      'aliases': aliases.toJson(),
      'category': category,
      if (address != null) 'address': address,
      'latitude': latitude,
      'longitude': longitude,
      if (website != null) 'website': website,
      if (description != null) 'description': description,
      'isVerified': isVerified,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static VenueInclude include() {
    return VenueInclude._();
  }

  static VenueIncludeList includeList({
    _is.WhereExpressionBuilder<VenueTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<VenueTable>? orderBy,
    _is.OrderByListBuilder<VenueTable>? orderByList,
    VenueInclude? include,
  }) {
    return VenueIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Venue.t),
      orderByList: orderByList?.call(Venue.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VenueImpl extends Venue {
  _VenueImpl({
    int? id,
    required String venueKey,
    required String canonicalName,
    required List<String> aliases,
    required String category,
    String? address,
    required double latitude,
    required double longitude,
    String? website,
    String? description,
    required bool isVerified,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         venueKey: venueKey,
         canonicalName: canonicalName,
         aliases: aliases,
         category: category,
         address: address,
         latitude: latitude,
         longitude: longitude,
         website: website,
         description: description,
         isVerified: isVerified,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Venue]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Venue copyWith({
    Object? id = _Undefined,
    String? venueKey,
    String? canonicalName,
    List<String>? aliases,
    String? category,
    Object? address = _Undefined,
    double? latitude,
    double? longitude,
    Object? website = _Undefined,
    Object? description = _Undefined,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Venue(
      id: id is int? ? id : this.id,
      venueKey: venueKey ?? this.venueKey,
      canonicalName: canonicalName ?? this.canonicalName,
      aliases: aliases ?? this.aliases.map((e0) => e0).toList(),
      category: category ?? this.category,
      address: address is String? ? address : this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      website: website is String? ? website : this.website,
      description: description is String? ? description : this.description,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class VenueUpdateTable extends _is.UpdateTable<VenueTable> {
  VenueUpdateTable(super.table);

  _is.ColumnValue<String, String> venueKey(String value) => _is.ColumnValue(
    table.venueKey,
    value,
  );

  _is.ColumnValue<String, String> canonicalName(String value) =>
      _is.ColumnValue(
        table.canonicalName,
        value,
      );

  _is.ColumnValue<List<String>, List<String>> aliases(List<String> value) =>
      _is.ColumnValue(
        table.aliases,
        value,
      );

  _is.ColumnValue<String, String> category(String value) => _is.ColumnValue(
    table.category,
    value,
  );

  _is.ColumnValue<String, String> address(String? value) => _is.ColumnValue(
    table.address,
    value,
  );

  _is.ColumnValue<double, double> latitude(double value) => _is.ColumnValue(
    table.latitude,
    value,
  );

  _is.ColumnValue<double, double> longitude(double value) => _is.ColumnValue(
    table.longitude,
    value,
  );

  _is.ColumnValue<String, String> website(String? value) => _is.ColumnValue(
    table.website,
    value,
  );

  _is.ColumnValue<String, String> description(String? value) => _is.ColumnValue(
    table.description,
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

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class VenueTable extends _is.Table<int?> {
  VenueTable({super.tableRelation}) : super(tableName: 'venue') {
    updateTable = VenueUpdateTable(this);
    venueKey = _is.ColumnString(
      'venueKey',
      this,
    );
    canonicalName = _is.ColumnString(
      'canonicalName',
      this,
    );
    aliases = _is.ColumnSerializable<List<String>>(
      'aliases',
      this,
    );
    category = _is.ColumnString(
      'category',
      this,
    );
    address = _is.ColumnString(
      'address',
      this,
    );
    latitude = _is.ColumnDouble(
      'latitude',
      this,
    );
    longitude = _is.ColumnDouble(
      'longitude',
      this,
    );
    website = _is.ColumnString(
      'website',
      this,
    );
    description = _is.ColumnString(
      'description',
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
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
    );
  }

  late final VenueUpdateTable updateTable;

  late final _is.ColumnString venueKey;

  late final _is.ColumnString canonicalName;

  late final _is.ColumnSerializable<List<String>> aliases;

  late final _is.ColumnString category;

  late final _is.ColumnString address;

  late final _is.ColumnDouble latitude;

  late final _is.ColumnDouble longitude;

  late final _is.ColumnString website;

  late final _is.ColumnString description;

  late final _is.ColumnBool isVerified;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    venueKey,
    canonicalName,
    aliases,
    category,
    address,
    latitude,
    longitude,
    website,
    description,
    isVerified,
    createdAt,
    updatedAt,
  ];
}

class VenueInclude extends _is.IncludeObject {
  VenueInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Venue.t;
}

class VenueIncludeList extends _is.IncludeList {
  VenueIncludeList._({
    _is.WhereExpressionBuilder<VenueTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Venue.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Venue.t;
}

class VenueRepository {
  const VenueRepository._();

  /// Returns a list of [Venue]s matching the given query parameters.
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
  Future<List<Venue>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<VenueTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<VenueTable>? orderBy,
    _is.OrderByListBuilder<VenueTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Venue>(
      where: where?.call(Venue.t),
      orderBy: orderBy?.call(Venue.t),
      orderByList: orderByList?.call(Venue.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Venue]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Venue.t`.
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
  _ida.Stream<List<Venue>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<VenueTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<VenueTable>? orderBy,
    _is.OrderByListBuilder<VenueTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Venue>(
      where: where?.call(Venue.t),
      orderBy: orderBy?.call(Venue.t),
      orderByList: orderByList?.call(Venue.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Venue] matching the given query parameters.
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
  Future<Venue?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<VenueTable>? where,
    int? offset,
    _is.OrderByBuilder<VenueTable>? orderBy,
    _is.OrderByListBuilder<VenueTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Venue>(
      where: where?.call(Venue.t),
      orderBy: orderBy?.call(Venue.t),
      orderByList: orderByList?.call(Venue.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Venue] by its [id] or null if no such row exists.
  Future<Venue?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Venue>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Venue]s in the list and returns the inserted rows.
  ///
  /// The returned [Venue]s will have their `id` fields set.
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
  Future<List<Venue>> insert(
    _is.DatabaseSession session,
    List<Venue> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Venue>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Venue] and returns the inserted row.
  ///
  /// The returned [Venue] will have its `id` field set.
  Future<Venue> insertRow(
    _is.DatabaseSession session,
    Venue row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Venue>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Venue]s in the list and returns the resulting rows.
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
  /// The returned [Venue]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Venue>> upsert(
    _is.DatabaseSession session,
    List<Venue> rows, {
    required _is.ColumnSelections<VenueTable> conflictColumns,
    _is.ColumnSelections<VenueTable>? updateColumns,
    _is.WhereExpressionBuilder<VenueTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Venue>(
      rows,
      conflictColumns: conflictColumns(Venue.t),
      updateColumns: updateColumns?.call(Venue.t),
      updateWhere: updateWhere?.call(Venue.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Venue] and returns the resulting row.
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
  /// The returned [Venue] will have its `id` field set.
  Future<Venue?> upsertRow(
    _is.DatabaseSession session,
    Venue row, {
    required _is.ColumnSelections<VenueTable> conflictColumns,
    _is.ColumnSelections<VenueTable>? updateColumns,
    _is.WhereExpressionBuilder<VenueTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Venue>(
      row,
      conflictColumns: conflictColumns(Venue.t),
      updateColumns: updateColumns?.call(Venue.t),
      updateWhere: updateWhere?.call(Venue.t),
      transaction: transaction,
    );
  }

  /// Updates all [Venue]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Venue>> update(
    _is.DatabaseSession session,
    List<Venue> rows, {
    _is.ColumnSelections<VenueTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Venue>(
      rows,
      columns: columns?.call(Venue.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Venue]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Venue> updateRow(
    _is.DatabaseSession session,
    Venue row, {
    _is.ColumnSelections<VenueTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Venue>(
      row,
      columns: columns?.call(Venue.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Venue] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Venue?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<VenueUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Venue>(
      id,
      columnValues: columnValues(Venue.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Venue]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Venue>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<VenueUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<VenueTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<VenueTable>? orderBy,
    _is.OrderByListBuilder<VenueTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Venue>(
      columnValues: columnValues(Venue.t.updateTable),
      where: where(Venue.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Venue.t),
      orderByList: orderByList?.call(Venue.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Venue]s in the list and returns the deleted rows.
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
  Future<List<Venue>> delete(
    _is.DatabaseSession session,
    List<Venue> rows, {
    _is.OrderByBuilder<VenueTable>? orderBy,
    _is.OrderByListBuilder<VenueTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Venue>(
      rows,
      orderBy: orderBy?.call(Venue.t),
      orderByList: orderByList?.call(Venue.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Venue].
  Future<Venue> deleteRow(
    _is.DatabaseSession session,
    Venue row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Venue>(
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
  Future<List<Venue>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<VenueTable> where,
    _is.OrderByBuilder<VenueTable>? orderBy,
    _is.OrderByListBuilder<VenueTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Venue>(
      where: where(Venue.t),
      orderBy: orderBy?.call(Venue.t),
      orderByList: orderByList?.call(Venue.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<VenueTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Venue>(
      where: where?.call(Venue.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Venue] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<VenueTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Venue>(
      where: where(Venue.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
