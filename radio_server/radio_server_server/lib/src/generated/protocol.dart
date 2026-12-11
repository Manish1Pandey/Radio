/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:radio_server_server/src/generated/channels/channel_report.dart'
    as _imv311fe;
import 'package:radio_server_server/src/generated/channels/live_channel.dart'
    as _i3ms7vcx;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'channels/blocked_device.dart' as _idku48nn;
import 'channels/channel_exception.dart' as _i98i00w8;
import 'channels/channel_report.dart' as _idj64onh;
import 'channels/channel_ticket.dart' as _ia7shvc4;
import 'channels/closed_channel.dart' as _i9ltzuif;
import 'channels/live_channel.dart' as _i2uep3lg;
export 'channels/blocked_device.dart';
export 'channels/channel_exception.dart';
export 'channels/channel_report.dart';
export 'channels/channel_ticket.dart';
export 'channels/closed_channel.dart';
export 'channels/live_channel.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_idku48nn.BlockedDevice>,
          _is.getType<_i98i00w8.ChannelException>,
          _is.getType<_idj64onh.ChannelReport>,
          _is.getType<_ia7shvc4.ChannelTicket>,
          _is.getType<_i9ltzuif.ClosedChannel>,
          _is.getType<_i2uep3lg.LiveChannel>,
          _is.getType<_idku48nn.BlockedDevice?>,
          _is.getType<_i98i00w8.ChannelException?>,
          _is.getType<_idj64onh.ChannelReport?>,
          _is.getType<_ia7shvc4.ChannelTicket?>,
          _is.getType<_i9ltzuif.ClosedChannel?>,
          _is.getType<_i2uep3lg.LiveChannel?>,
          _is.getType<List<_i3ms7vcx.LiveChannel>>,
          _is.getType<List<_imv311fe.ChannelReport>>,
        ],
        modules: const [_isp.Protocol.new],
        classNames: const [
          'BlockedDevice',
          'ChannelException',
          'ChannelReport',
          'ChannelTicket',
          'ClosedChannel',
          'LiveChannel',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'blocked_device',
      dartName: 'BlockedDevice',
      schema: 'public',
      module: 'radio_server',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'deviceId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'blocked_device_id_unique',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'deviceId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'channel_report',
      dartName: 'ChannelReport',
      schema: 'public',
      module: 'radio_server',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'channel',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'deviceId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'broadcasterId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'closed_channel',
      dartName: 'ClosedChannel',
      schema: 'public',
      module: 'radio_server',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'channel',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'until',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'closed_channel_number',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'channel',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _idku48nn.BlockedDevice) {
      return _idku48nn.BlockedDevice.fromJson(data) as T;
    }
    if (t == _i98i00w8.ChannelException) {
      return _i98i00w8.ChannelException.fromJson(data) as T;
    }
    if (t == _idj64onh.ChannelReport) {
      return _idj64onh.ChannelReport.fromJson(data) as T;
    }
    if (t == _ia7shvc4.ChannelTicket) {
      return _ia7shvc4.ChannelTicket.fromJson(data) as T;
    }
    if (t == _i9ltzuif.ClosedChannel) {
      return _i9ltzuif.ClosedChannel.fromJson(data) as T;
    }
    if (t == _i2uep3lg.LiveChannel) {
      return _i2uep3lg.LiveChannel.fromJson(data) as T;
    }
    if (t == _is.getType<_idku48nn.BlockedDevice?>()) {
      return (data != null ? _idku48nn.BlockedDevice.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i98i00w8.ChannelException?>()) {
      return (data != null ? _i98i00w8.ChannelException.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_idj64onh.ChannelReport?>()) {
      return (data != null ? _idj64onh.ChannelReport.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ia7shvc4.ChannelTicket?>()) {
      return (data != null ? _ia7shvc4.ChannelTicket.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i9ltzuif.ClosedChannel?>()) {
      return (data != null ? _i9ltzuif.ClosedChannel.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i2uep3lg.LiveChannel?>()) {
      return (data != null ? _i2uep3lg.LiveChannel.fromJson(data) : null) as T;
    }
    if (t == List<_i3ms7vcx.LiveChannel>) {
      return (data as List)
              .map((e) => deserialize<_i3ms7vcx.LiveChannel>(e))
              .toList()
          as T;
    }
    if (t == List<_imv311fe.ChannelReport>) {
      return (data as List)
              .map((e) => deserialize<_imv311fe.ChannelReport>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _idku48nn.BlockedDevice => 'BlockedDevice',
      _i98i00w8.ChannelException => 'ChannelException',
      _idj64onh.ChannelReport => 'ChannelReport',
      _ia7shvc4.ChannelTicket => 'ChannelTicket',
      _i9ltzuif.ClosedChannel => 'ClosedChannel',
      _i2uep3lg.LiveChannel => 'LiveChannel',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'radio_server.',
        '',
      );
    }

    switch (data) {
      case _idku48nn.BlockedDevice():
        return 'BlockedDevice';
      case _i98i00w8.ChannelException():
        return 'ChannelException';
      case _idj64onh.ChannelReport():
        return 'ChannelReport';
      case _ia7shvc4.ChannelTicket():
        return 'ChannelTicket';
      case _i9ltzuif.ClosedChannel():
        return 'ClosedChannel';
      case _i2uep3lg.LiveChannel():
        return 'LiveChannel';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'BlockedDevice') {
      return deserialize<_idku48nn.BlockedDevice>(data['data']);
    }
    if (dataClassName == 'ChannelException') {
      return deserialize<_i98i00w8.ChannelException>(data['data']);
    }
    if (dataClassName == 'ChannelReport') {
      return deserialize<_idj64onh.ChannelReport>(data['data']);
    }
    if (dataClassName == 'ChannelTicket') {
      return deserialize<_ia7shvc4.ChannelTicket>(data['data']);
    }
    if (dataClassName == 'ClosedChannel') {
      return deserialize<_i9ltzuif.ClosedChannel>(data['data']);
    }
    if (dataClassName == 'LiveChannel') {
      return deserialize<_i2uep3lg.LiveChannel>(data['data']);
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _idku48nn.BlockedDevice:
        return _idku48nn.BlockedDevice.t;
      case _idj64onh.ChannelReport:
        return _idj64onh.ChannelReport.t;
      case _i9ltzuif.ClosedChannel:
        return _i9ltzuif.ClosedChannel.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'radio_server';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _isp.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
