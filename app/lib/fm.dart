import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

const _unavailable = 'FM is not available on this phone.';

class FmException implements Exception {
  const FmException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Talks to the root FM controller (fmhelper) over its standard input and output.
class Fm {
  Process? _process;
  final _lines = StreamController<String>.broadcast();

  /// Completes when the controller process ends for any reason.
  void Function()? onExit;

  bool get isOn => _process != null;

  Future<void>? _starting;

  /// Safe to call repeatedly: later calls wait for the first one to finish.
  Future<void> start() {
    if (_starting != null) return _starting!;
    if (isOn) return Future.value();
    return _starting = _start().whenComplete(() => _starting = null);
  }

  Future<void> _start() async {
    final dir = await getApplicationSupportDirectory();
    final script = await _unpack(dir.path, 'run.sh');
    final jar = await _unpack(dir.path, 'fmhelper.jar');

    final Process process;
    try {
      process = await Process.start('su', ['-c', 'sh $script $jar']);
    } on ProcessException {
      throw const FmException(_unavailable);
    }
    _process = process;
    for (final stream in [process.stdout, process.stderr]) {
      stream
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen(_lines.add);
    }
    process.exitCode.then((_) {
      if (_process != process) return;
      _process = null;
      _lines.add('exit');
      onExit?.call();
    });

    try {
      // The long wait covers the root permission prompt.
      final reply = await _send('on', 'ok on', const Duration(seconds: 30));
      if (!reply.endsWith('true')) {
        throw const FmException('The FM chip did not switch on.');
      }
    } catch (_) {
      await stop();
      rethrow;
    }
  }

  Future<String> _unpack(String dir, String name) async {
    final data = await rootBundle.load('assets/fm/$name');
    final file = File('$dir/$name');
    if (await file.exists()) await file.delete();
    await file.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
    return file.path;
  }

  Future<String> _send(
    String command,
    String expect, [
    Duration timeout = const Duration(seconds: 8),
  ]) async {
    final process = _process;
    if (process == null) throw const FmException('FM is off.');
    final reply = _lines.stream
        .firstWhere(
          (line) =>
              line.startsWith(expect) ||
              line == 'exit' ||
              line.startsWith('error '),
        )
        .timeout(timeout);
    process.stdin.writeln(command);
    try {
      final line = await reply;
      if (line == 'exit') {
        throw const FmException(_unavailable);
      }
      if (line.startsWith('error ')) {
        throw const FmException('The FM radio could not do that.');
      }
      return line;
    } on TimeoutException {
      throw const FmException('The FM radio did not respond.');
    }
  }

  Future<void> tune(int khz) => _send('tune $khz', 'event tuned');

  /// Returns the next frequency with a station.
  Future<int> seek({required bool up}) async {
    final line = await _send(
      'seek ${up ? 'up' : 'down'}',
      'event found',
      const Duration(seconds: 20),
    );
    return int.parse(line.split(' ').last);
  }

  Future<void> play() => _send('play', 'ok play');
  Future<void> mute() => _send('stop', 'ok stop');
  Future<void> output({required bool speaker}) =>
      _send('output ${speaker ? 'speaker' : 'earphones'}', 'ok play');

  Future<void> stop() async {
    final process = _process;
    if (process == null) return;
    _process = null;
    try {
      process.stdin.writeln('quit');
      await process.stdin.close();
    } catch (_) {
      // The controller already ended.
    }
    await process.exitCode.timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        process.kill();
        return -1;
      },
    );
  }
}
