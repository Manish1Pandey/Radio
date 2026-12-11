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

/// A listener's report about a channel.
abstract class ChannelReport
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ChannelReport._({
    this.id,
    required this.channel,
    required this.deviceId,
    this.broadcasterId,
    required this.reason,
    required this.createdAt,
  });

  factory ChannelReport({
    int? id,
    required int channel,
    required String deviceId,
    String? broadcasterId,
    required String reason,
    required DateTime createdAt,
  }) = _ChannelReportImpl;

  factory ChannelReport.fromJson(Map<String, dynamic> jsonSerialization) {
    return ChannelReport(
      id: jsonSerialization['id'] as int?,
      channel: jsonSerialization['channel'] as int,
      deviceId: jsonSerialization['deviceId'] as String,
      broadcasterId: jsonSerialization['broadcasterId'] as String?,
      reason: jsonSerialization['reason'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = ChannelReportTable();

  static const db = ChannelReportRepository._();

  @override
  int? id;

  int channel;

  /// The reporting phone.
  String deviceId;

  /// The broadcasting phone at the time, when known.
  String? broadcasterId;

  String reason;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ChannelReport]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ChannelReport copyWith({
    int? id,
    int? channel,
    String? deviceId,
    String? broadcasterId,
    String? reason,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ChannelReport',
      if (id != null) 'id': id,
      'channel': channel,
      'deviceId': deviceId,
      if (broadcasterId != null) 'broadcasterId': broadcasterId,
      'reason': reason,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ChannelReport',
      if (id != null) 'id': id,
      'channel': channel,
      'deviceId': deviceId,
      if (broadcasterId != null) 'broadcasterId': broadcasterId,
      'reason': reason,
      'createdAt': createdAt.toJson(),
    };
  }

  static ChannelReportInclude include() {
    return ChannelReportInclude._();
  }

  static ChannelReportIncludeList includeList({
    _is.WhereExpressionBuilder<ChannelReportTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ChannelReportTable>? orderBy,
    _is.OrderByListBuilder<ChannelReportTable>? orderByList,
    ChannelReportInclude? include,
  }) {
    return ChannelReportIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ChannelReport.t),
      orderByList: orderByList?.call(ChannelReport.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ChannelReportImpl extends ChannelReport {
  _ChannelReportImpl({
    int? id,
    required int channel,
    required String deviceId,
    String? broadcasterId,
    required String reason,
    required DateTime createdAt,
  }) : super._(
         id: id,
         channel: channel,
         deviceId: deviceId,
         broadcasterId: broadcasterId,
         reason: reason,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ChannelReport]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ChannelReport copyWith({
    Object? id = _Undefined,
    int? channel,
    String? deviceId,
    Object? broadcasterId = _Undefined,
    String? reason,
    DateTime? createdAt,
  }) {
    return ChannelReport(
      id: id is int? ? id : this.id,
      channel: channel ?? this.channel,
      deviceId: deviceId ?? this.deviceId,
      broadcasterId: broadcasterId is String?
          ? broadcasterId
          : this.broadcasterId,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class ChannelReportUpdateTable extends _is.UpdateTable<ChannelReportTable> {
  ChannelReportUpdateTable(super.table);

  _is.ColumnValue<int, int> channel(int value) => _is.ColumnValue(
    table.channel,
    value,
  );

  _is.ColumnValue<String, String> deviceId(String value) => _is.ColumnValue(
    table.deviceId,
    value,
  );

  _is.ColumnValue<String, String> broadcasterId(String? value) =>
      _is.ColumnValue(
        table.broadcasterId,
        value,
      );

  _is.ColumnValue<String, String> reason(String value) => _is.ColumnValue(
    table.reason,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class ChannelReportTable extends _is.Table<int?> {
  ChannelReportTable({super.tableRelation})
    : super(tableName: 'channel_report') {
    updateTable = ChannelReportUpdateTable(this);
    channel = _is.ColumnInt(
      'channel',
      this,
    );
    deviceId = _is.ColumnString(
      'deviceId',
      this,
    );
    broadcasterId = _is.ColumnString(
      'broadcasterId',
      this,
    );
    reason = _is.ColumnString(
      'reason',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final ChannelReportUpdateTable updateTable;

  late final _is.ColumnInt channel;

  /// The reporting phone.
  late final _is.ColumnString deviceId;

  /// The broadcasting phone at the time, when known.
  late final _is.ColumnString broadcasterId;

  late final _is.ColumnString reason;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    channel,
    deviceId,
    broadcasterId,
    reason,
    createdAt,
  ];
}

class ChannelReportInclude extends _is.IncludeObject {
  ChannelReportInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ChannelReport.t;
}

class ChannelReportIncludeList extends _is.IncludeList {
  ChannelReportIncludeList._({
    _is.WhereExpressionBuilder<ChannelReportTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ChannelReport.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ChannelReport.t;
}

class ChannelReportRepository {
  const ChannelReportRepository._();

  /// Returns a list of [ChannelReport]s matching the given query parameters.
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
  Future<List<ChannelReport>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ChannelReportTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ChannelReportTable>? orderBy,
    _is.OrderByListBuilder<ChannelReportTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ChannelReport>(
      where: where?.call(ChannelReport.t),
      orderBy: orderBy?.call(ChannelReport.t),
      orderByList: orderByList?.call(ChannelReport.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ChannelReport]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ChannelReport.t`.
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
  _ida.Stream<List<ChannelReport>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ChannelReportTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ChannelReportTable>? orderBy,
    _is.OrderByListBuilder<ChannelReportTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ChannelReport>(
      where: where?.call(ChannelReport.t),
      orderBy: orderBy?.call(ChannelReport.t),
      orderByList: orderByList?.call(ChannelReport.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ChannelReport] matching the given query parameters.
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
  Future<ChannelReport?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ChannelReportTable>? where,
    int? offset,
    _is.OrderByBuilder<ChannelReportTable>? orderBy,
    _is.OrderByListBuilder<ChannelReportTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ChannelReport>(
      where: where?.call(ChannelReport.t),
      orderBy: orderBy?.call(ChannelReport.t),
      orderByList: orderByList?.call(ChannelReport.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ChannelReport] by its [id] or null if no such row exists.
  Future<ChannelReport?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ChannelReport>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ChannelReport]s in the list and returns the inserted rows.
  ///
  /// The returned [ChannelReport]s will have their `id` fields set.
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
  Future<List<ChannelReport>> insert(
    _is.DatabaseSession session,
    List<ChannelReport> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ChannelReport>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ChannelReport] and returns the inserted row.
  ///
  /// The returned [ChannelReport] will have its `id` field set.
  Future<ChannelReport> insertRow(
    _is.DatabaseSession session,
    ChannelReport row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ChannelReport>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ChannelReport]s in the list and returns the resulting rows.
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
  /// The returned [ChannelReport]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ChannelReport>> upsert(
    _is.DatabaseSession session,
    List<ChannelReport> rows, {
    required _is.ColumnSelections<ChannelReportTable> conflictColumns,
    _is.ColumnSelections<ChannelReportTable>? updateColumns,
    _is.WhereExpressionBuilder<ChannelReportTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ChannelReport>(
      rows,
      conflictColumns: conflictColumns(ChannelReport.t),
      updateColumns: updateColumns?.call(ChannelReport.t),
      updateWhere: updateWhere?.call(ChannelReport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ChannelReport] and returns the resulting row.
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
  /// The returned [ChannelReport] will have its `id` field set.
  Future<ChannelReport?> upsertRow(
    _is.DatabaseSession session,
    ChannelReport row, {
    required _is.ColumnSelections<ChannelReportTable> conflictColumns,
    _is.ColumnSelections<ChannelReportTable>? updateColumns,
    _is.WhereExpressionBuilder<ChannelReportTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ChannelReport>(
      row,
      conflictColumns: conflictColumns(ChannelReport.t),
      updateColumns: updateColumns?.call(ChannelReport.t),
      updateWhere: updateWhere?.call(ChannelReport.t),
      transaction: transaction,
    );
  }

  /// Updates all [ChannelReport]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ChannelReport>> update(
    _is.DatabaseSession session,
    List<ChannelReport> rows, {
    _is.ColumnSelections<ChannelReportTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ChannelReport>(
      rows,
      columns: columns?.call(ChannelReport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ChannelReport]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ChannelReport> updateRow(
    _is.DatabaseSession session,
    ChannelReport row, {
    _is.ColumnSelections<ChannelReportTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ChannelReport>(
      row,
      columns: columns?.call(ChannelReport.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ChannelReport] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ChannelReport?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ChannelReportUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ChannelReport>(
      id,
      columnValues: columnValues(ChannelReport.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ChannelReport]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ChannelReport>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ChannelReportUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ChannelReportTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ChannelReportTable>? orderBy,
    _is.OrderByListBuilder<ChannelReportTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ChannelReport>(
      columnValues: columnValues(ChannelReport.t.updateTable),
      where: where(ChannelReport.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ChannelReport.t),
      orderByList: orderByList?.call(ChannelReport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ChannelReport]s in the list and returns the deleted rows.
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
  Future<List<ChannelReport>> delete(
    _is.DatabaseSession session,
    List<ChannelReport> rows, {
    _is.OrderByBuilder<ChannelReportTable>? orderBy,
    _is.OrderByListBuilder<ChannelReportTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ChannelReport>(
      rows,
      orderBy: orderBy?.call(ChannelReport.t),
      orderByList: orderByList?.call(ChannelReport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ChannelReport].
  Future<ChannelReport> deleteRow(
    _is.DatabaseSession session,
    ChannelReport row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ChannelReport>(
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
  Future<List<ChannelReport>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ChannelReportTable> where,
    _is.OrderByBuilder<ChannelReportTable>? orderBy,
    _is.OrderByListBuilder<ChannelReportTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ChannelReport>(
      where: where(ChannelReport.t),
      orderBy: orderBy?.call(ChannelReport.t),
      orderByList: orderByList?.call(ChannelReport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ChannelReportTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ChannelReport>(
      where: where?.call(ChannelReport.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ChannelReport] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ChannelReportTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ChannelReport>(
      where: where(ChannelReport.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
