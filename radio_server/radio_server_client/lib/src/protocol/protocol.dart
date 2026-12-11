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
import 'package:radio_server_client/src/protocol/channels/channel_report.dart'
    as _ilmqq0ua;
import 'package:radio_server_client/src/protocol/channels/live_channel.dart'
    as _ig6az0gx;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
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
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_idku48nn.BlockedDevice>,
          _isc.getType<_i98i00w8.ChannelException>,
          _isc.getType<_idj64onh.ChannelReport>,
          _isc.getType<_ia7shvc4.ChannelTicket>,
          _isc.getType<_i9ltzuif.ClosedChannel>,
          _isc.getType<_i2uep3lg.LiveChannel>,
          _isc.getType<_idku48nn.BlockedDevice?>,
          _isc.getType<_i98i00w8.ChannelException?>,
          _isc.getType<_idj64onh.ChannelReport?>,
          _isc.getType<_ia7shvc4.ChannelTicket?>,
          _isc.getType<_i9ltzuif.ClosedChannel?>,
          _isc.getType<_i2uep3lg.LiveChannel?>,
          _isc.getType<List<_ig6az0gx.LiveChannel>>,
          _isc.getType<List<_ilmqq0ua.ChannelReport>>,
        ],
        modules: const [],
        classNames: const [
          'BlockedDevice',
          'ChannelException',
          'ChannelReport',
          'ChannelTicket',
          'ClosedChannel',
          'LiveChannel',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _isc.getType<_idku48nn.BlockedDevice?>()) {
      return (data != null ? _idku48nn.BlockedDevice.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i98i00w8.ChannelException?>()) {
      return (data != null ? _i98i00w8.ChannelException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_idj64onh.ChannelReport?>()) {
      return (data != null ? _idj64onh.ChannelReport.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ia7shvc4.ChannelTicket?>()) {
      return (data != null ? _ia7shvc4.ChannelTicket.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i9ltzuif.ClosedChannel?>()) {
      return (data != null ? _i9ltzuif.ClosedChannel.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i2uep3lg.LiveChannel?>()) {
      return (data != null ? _i2uep3lg.LiveChannel.fromJson(data) : null) as T;
    }
    if (t == List<_ig6az0gx.LiveChannel>) {
      return (data as List)
              .map((e) => deserialize<_ig6az0gx.LiveChannel>(e))
              .toList()
          as T;
    }
    if (t == List<_ilmqq0ua.ChannelReport>) {
      return (data as List)
              .map((e) => deserialize<_ilmqq0ua.ChannelReport>(e))
              .toList()
          as T;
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
    return super.deserializeByClassName(data);
  }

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
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
