import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../station.dart';
import '../theme.dart';

/// Two colours from a name, the same every time. The fallback while a logo has
/// not been read yet, and for logos with no colour in them.
(Color, Color) seedColors(String seed) {
  var hash = 17;
  for (final unit in seed.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  final hue = (hash % 360).toDouble();
  return _pair(hue, (hue + 70) % 360);
}

(Color, Color) _pair(double a, double b) => (
  HSLColor.fromAHSL(1, a, 0.85, 0.58).toColor(),
  HSLColor.fromAHSL(1, b, 0.8, 0.62).toColor(),
);

/// The colours of each station's own logo. A station shows name-based colours
/// for a moment, then switches to its logo's colours once they are read.
class LogoPalette extends ChangeNotifier {
  LogoPalette._();

  static final instance = LogoPalette._();

  static const _saved = 'logoHues';
  static const _keep = 400;

  /// Station id to the two hues read from its logo, newest last.
  final _hues = <String, (double, double)>{};
  final _tried = <String>{};
  final _waiting = <Station>[];
  var _workers = 0;
  Timer? _tell;

  /// Loads what earlier runs learned, so colours are right from the first frame.
  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    for (final line in prefs.getStringList(_saved) ?? const <String>[]) {
      final parts = line.split('\t');
      final a = parts.length == 3 ? double.tryParse(parts[1]) : null;
      final b = parts.length == 3 ? double.tryParse(parts[2]) : null;
      if (a != null && b != null) _hues[parts[0]] = (a, b);
    }
  }

  Future<void> _remember() async {
    while (_hues.length > _keep) {
      _hues.remove(_hues.keys.first);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_saved, [
      for (final entry in _hues.entries)
        '${entry.key}\t${entry.value.$1.toStringAsFixed(1)}\t${entry.value.$2.toStringAsFixed(1)}',
    ]);
  }

  (Color, Color) colorsFor(Station station) {
    final hues = _hues[station.id];
    if (hues != null) return _pair(hues.$1, hues.$2);
    // Someone is looking at this one: read it before the rest of the queue.
    final waiting = _waiting.indexWhere((item) => item.id == station.id);
    if (waiting > 0) {
      _waiting.insert(0, _waiting.removeAt(waiting));
    } else if (waiting < 0) {
      prefetch([station]);
      final added = _waiting.indexWhere((item) => item.id == station.id);
      if (added > 0) _waiting.insert(0, _waiting.removeAt(added));
    }
    // A station with a logo starts from the app's colours and fades to the logo's;
    // one without a logo has nothing to read, so it keeps its name colours.
    return station.logo.isEmpty ? seedColors(station.id) : (teal, violet);
  }

  /// Reads the logos of a whole list in the background, a few at a time, so
  /// their colours are ready before the rows are looked at.
  void prefetch(Iterable<Station> stations) {
    for (final station in stations) {
      if (station.logo.isNotEmpty &&
          !_hues.containsKey(station.id) &&
          _tried.add(station.id)) {
        _waiting.add(station);
      }
    }
    while (_workers < 6 && _waiting.isNotEmpty) {
      _workers++;
      _work();
    }
  }

  Future<void> _work() async {
    while (_waiting.isNotEmpty) {
      await _read(_waiting.removeAt(0));
    }
    if (--_workers == 0) _remember();
  }

  /// Rows redraw in batches, not once per logo.
  void _tellSoon() {
    _tell ??= Timer(const Duration(milliseconds: 250), () {
      _tell = null;
      notifyListeners();
    });
  }

  Future<void> _read(Station station) async {
    try {
      final response = await http
          .get(Uri.parse(station.logo))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) return;
      final codec = await ui.instantiateImageCodec(
        response.bodyBytes,
        targetWidth: 32,
      );
      final frame = await codec.getNextFrame();
      final data = await frame.image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      final hues = data == null
          ? null
          : _strongest(data, frame.image.width, frame.image.height);
      frame.image.dispose();
      codec.dispose();
      if (hues == null) return;
      _hues[station.id] = hues;
      _tellSoon();
    } catch (_) {
      // Not a picture Flutter can read, or no network: keep the name colours.
    }
  }

  /// The most colourful hue in the picture, and a second one when the logo has two.
  (double, double)? _strongest(ByteData pixels, int width, int height) {
    final weight = List.filled(36, 0.0);
    final hueSum = List.filled(36, 0.0);
    for (var i = 0; i < width * height; i++) {
      if (pixels.getUint8(i * 4 + 3) < 200) continue;
      final colour = HSVColor.fromColor(
        Color.fromARGB(
          255,
          pixels.getUint8(i * 4),
          pixels.getUint8(i * 4 + 1),
          pixels.getUint8(i * 4 + 2),
        ),
      );
      // Greys, whites and near-blacks say nothing about the logo's colour.
      if (colour.saturation < 0.3 || colour.value < 0.3) continue;
      final strength = colour.saturation * colour.value;
      final bucket = (colour.hue / 10).floor() % 36;
      weight[bucket] += strength;
      hueSum[bucket] += colour.hue * strength;
    }
    var top = 0;
    for (var i = 1; i < 36; i++) {
      if (weight[i] > weight[top]) top = i;
    }
    if (weight[top] < 3) return null; // a grey logo
    final first = hueSum[top] / weight[top];
    var second = -1;
    for (var i = 0; i < 36; i++) {
      final apart = (i - top).abs();
      if (apart < 4 || 36 - apart < 4) continue; // too close to the first
      if (weight[i] >= weight[top] * 0.35 &&
          (second < 0 || weight[i] > weight[second])) {
        second = i;
      }
    }
    final other = second < 0
        ? (first + 60) % 360
        : hueSum[second] / weight[second];
    return (first, other);
  }
}

/// What a station's display and name use: its logo's colours, or the app's own
/// teal and violet when it has no station (FM, Nearby).
(Color, Color) colorsOf(Station? station) =>
    station == null ? (teal, violet) : LogoPalette.instance.colorsFor(station);
