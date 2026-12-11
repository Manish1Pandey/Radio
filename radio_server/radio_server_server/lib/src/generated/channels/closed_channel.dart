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

/// A channel number that is shut for a while.
abstract class ClosedChannel
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ClosedChannel._({
    this.id,
    required this.channel,
    required this.until,
    required this.reason,
  });

  factory ClosedChannel({
    int? id,
    required int channel,
    required DateTime until,
    required String reason,
  }) = _ClosedChannelImpl;

  factory ClosedChannel.fromJson(Map<String, dynamic> jsonSerialization) {
    return ClosedChannel(
      id: jsonSerialization['id'] as int?,
      channel: jsonSerialization['channel'] as int,
      until: _is.DateTimeJsonExtension.fromJson(jsonSerialization['until']),
      reason: jsonSerialization['reason'] as String,
    );
  }

  static final t = ClosedChannelTable();

  static const db = ClosedChannelRepository._();

  @override
  int? id;

  int channel;

  DateTime until;

  String reason;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ClosedChannel]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ClosedChannel copyWith({
    int? id,
    int? channel,
    DateTime? until,
    String? reason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ClosedChannel',
      if (id != null) 'id': id,
      'channel': channel,
      'until': until.toJson(),
      'reason': reason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ClosedChannel',
      if (id != null) 'id': id,
      'channel': channel,
      'until': until.toJson(),
      'reason': reason,
    };
  }

  static ClosedChannelInclude include() {
    return ClosedChannelInclude._();
  }

  static ClosedChannelIncludeList includeList({
    _is.WhereExpressionBuilder<ClosedChannelTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ClosedChannelTable>? orderBy,
    _is.OrderByListBuilder<ClosedChannelTable>? orderByList,
    ClosedChannelInclude? include,
  }) {
    return ClosedChannelIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ClosedChannel.t),
      orderByList: orderByList?.call(ClosedChannel.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ClosedChannelImpl extends ClosedChannel {
  _ClosedChannelImpl({
    int? id,
    required int channel,
    required DateTime until,
    required String reason,
  }) : super._(
         id: id,
         channel: channel,
         until: until,
         reason: reason,
       );

  /// Returns a shallow copy of this [ClosedChannel]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ClosedChannel copyWith({
    Object? id = _Undefined,
    int? channel,
    DateTime? until,
    String? reason,
  }) {
    return ClosedChannel(
      id: id is int? ? id : this.id,
      channel: channel ?? this.channel,
      until: until ?? this.until,
      reason: reason ?? this.reason,
    );
  }
}

class ClosedChannelUpdateTable extends _is.UpdateTable<ClosedChannelTable> {
  ClosedChannelUpdateTable(super.table);

  _is.ColumnValue<int, int> channel(int value) => _is.ColumnValue(
    table.channel,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> until(DateTime value) => _is.ColumnValue(
    table.until,
    value,
  );

  _is.ColumnValue<String, String> reason(String value) => _is.ColumnValue(
    table.reason,
    value,
  );
}

class ClosedChannelTable extends _is.Table<int?> {
  ClosedChannelTable({super.tableRelation})
    : super(tableName: 'closed_channel') {
    updateTable = ClosedChannelUpdateTable(this);
    channel = _is.ColumnInt(
      'channel',
      this,
    );
    until = _is.ColumnDateTime(
      'until',
      this,
    );
    reason = _is.ColumnString(
      'reason',
      this,
    );
  }

  late final ClosedChannelUpdateTable updateTable;

  late final _is.ColumnInt channel;

  late final _is.ColumnDateTime until;

  late final _is.ColumnString reason;

  @override
  List<_is.Column> get columns => [
    id,
    channel,
    until,
    reason,
  ];
}

class ClosedChannelInclude extends _is.IncludeObject {
  ClosedChannelInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ClosedChannel.t;
}

class ClosedChannelIncludeList extends _is.IncludeList {
  ClosedChannelIncludeList._({
    _is.WhereExpressionBuilder<ClosedChannelTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ClosedChannel.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ClosedChannel.t;
}

class ClosedChannelRepository {
  const ClosedChannelRepository._();

  /// Returns a list of [ClosedChannel]s matching the given query parameters.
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
  Future<List<ClosedChannel>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ClosedChannelTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ClosedChannelTable>? orderBy,
    _is.OrderByListBuilder<ClosedChannelTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ClosedChannel>(
      where: where?.call(ClosedChannel.t),
      orderBy: orderBy?.call(ClosedChannel.t),
      orderByList: orderByList?.call(ClosedChannel.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ClosedChannel]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ClosedChannel.t`.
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
  _ida.Stream<List<ClosedChannel>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ClosedChannelTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ClosedChannelTable>? orderBy,
    _is.OrderByListBuilder<ClosedChannelTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ClosedChannel>(
      where: where?.call(ClosedChannel.t),
      orderBy: orderBy?.call(ClosedChannel.t),
      orderByList: orderByList?.call(ClosedChannel.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ClosedChannel] matching the given query parameters.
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
  Future<ClosedChannel?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ClosedChannelTable>? where,
    int? offset,
    _is.OrderByBuilder<ClosedChannelTable>? orderBy,
    _is.OrderByListBuilder<ClosedChannelTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ClosedChannel>(
      where: where?.call(ClosedChannel.t),
      orderBy: orderBy?.call(ClosedChannel.t),
      orderByList: orderByList?.call(ClosedChannel.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ClosedChannel] by its [id] or null if no such row exists.
  Future<ClosedChannel?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ClosedChannel>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ClosedChannel]s in the list and returns the inserted rows.
  ///
  /// The returned [ClosedChannel]s will have their `id` fields set.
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
  Future<List<ClosedChannel>> insert(
    _is.DatabaseSession session,
    List<ClosedChannel> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ClosedChannel>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ClosedChannel] and returns the inserted row.
  ///
  /// The returned [ClosedChannel] will have its `id` field set.
  Future<ClosedChannel> insertRow(
    _is.DatabaseSession session,
    ClosedChannel row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ClosedChannel>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ClosedChannel]s in the list and returns the resulting rows.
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
  /// The returned [ClosedChannel]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ClosedChannel>> upsert(
    _is.DatabaseSession session,
    List<ClosedChannel> rows, {
    required _is.ColumnSelections<ClosedChannelTable> conflictColumns,
    _is.ColumnSelections<ClosedChannelTable>? updateColumns,
    _is.WhereExpressionBuilder<ClosedChannelTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ClosedChannel>(
      rows,
      conflictColumns: conflictColumns(ClosedChannel.t),
      updateColumns: updateColumns?.call(ClosedChannel.t),
      updateWhere: updateWhere?.call(ClosedChannel.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ClosedChannel] and returns the resulting row.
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
  /// The returned [ClosedChannel] will have its `id` field set.
  Future<ClosedChannel?> upsertRow(
    _is.DatabaseSession session,
    ClosedChannel row, {
    required _is.ColumnSelections<ClosedChannelTable> conflictColumns,
    _is.ColumnSelections<ClosedChannelTable>? updateColumns,
    _is.WhereExpressionBuilder<ClosedChannelTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ClosedChannel>(
      row,
      conflictColumns: conflictColumns(ClosedChannel.t),
      updateColumns: updateColumns?.call(ClosedChannel.t),
      updateWhere: updateWhere?.call(ClosedChannel.t),
      transaction: transaction,
    );
  }

  /// Updates all [ClosedChannel]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ClosedChannel>> update(
    _is.DatabaseSession session,
    List<ClosedChannel> rows, {
    _is.ColumnSelections<ClosedChannelTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ClosedChannel>(
      rows,
      columns: columns?.call(ClosedChannel.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ClosedChannel]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ClosedChannel> updateRow(
    _is.DatabaseSession session,
    ClosedChannel row, {
    _is.ColumnSelections<ClosedChannelTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ClosedChannel>(
      row,
      columns: columns?.call(ClosedChannel.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ClosedChannel] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ClosedChannel?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ClosedChannelUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ClosedChannel>(
      id,
      columnValues: columnValues(ClosedChannel.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ClosedChannel]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ClosedChannel>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ClosedChannelUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ClosedChannelTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ClosedChannelTable>? orderBy,
    _is.OrderByListBuilder<ClosedChannelTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ClosedChannel>(
      columnValues: columnValues(ClosedChannel.t.updateTable),
      where: where(ClosedChannel.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ClosedChannel.t),
      orderByList: orderByList?.call(ClosedChannel.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ClosedChannel]s in the list and returns the deleted rows.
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
  Future<List<ClosedChannel>> delete(
    _is.DatabaseSession session,
    List<ClosedChannel> rows, {
    _is.OrderByBuilder<ClosedChannelTable>? orderBy,
    _is.OrderByListBuilder<ClosedChannelTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ClosedChannel>(
      rows,
      orderBy: orderBy?.call(ClosedChannel.t),
      orderByList: orderByList?.call(ClosedChannel.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ClosedChannel].
  Future<ClosedChannel> deleteRow(
    _is.DatabaseSession session,
    ClosedChannel row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ClosedChannel>(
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
  Future<List<ClosedChannel>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ClosedChannelTable> where,
    _is.OrderByBuilder<ClosedChannelTable>? orderBy,
    _is.OrderByListBuilder<ClosedChannelTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ClosedChannel>(
      where: where(ClosedChannel.t),
      orderBy: orderBy?.call(ClosedChannel.t),
      orderByList: orderByList?.call(ClosedChannel.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ClosedChannelTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ClosedChannel>(
      where: where?.call(ClosedChannel.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ClosedChannel] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ClosedChannelTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ClosedChannel>(
      where: where(ClosedChannel.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
