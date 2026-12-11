import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';

import '../player.dart';
import '../theme.dart';

/// What the visual shows. It follows the player: dim and still when stopped,
/// a fast radar sweep while connecting, bright and pulsing while on air.
enum VisualMode { idle, connecting, playing, error }

VisualMode visualModeOf(RadioPlayer player) {
  if (player.error != null) return VisualMode.error;
  return switch (player.status) {
    PlayerStatus.loading => VisualMode.connecting,
    PlayerStatus.playing => VisualMode.playing,
    _ => VisualMode.idle,
  };
}

const _red = Color(0xFFFF6B6B);

class _Dot {
  _Dot(Random random)
    : orbit = 0.5 + random.nextDouble() * 0.5,
      speed = (random.nextBool() ? 1 : -1) * (0.15 + random.nextDouble() * 0.5),
      phase = random.nextDouble() * pi * 2,
      size = 1 + random.nextDouble() * 1.8,
      tint = random.nextDouble();

  final double orbit;
  final double speed;
  final double phase;
  final double size;
  final double tint;
}

List<_Dot> _makeField() {
  final random = Random(3);
  return List.generate(22, (_) => _Dot(random));
}

/// A neon radar-and-rings display drawn straight onto the canvas.
class RadioVisualGame extends FlameGame {
  VisualMode mode = VisualMode.idle;
  Color colorA = teal; // where the colours are heading
  Color colorB = violet;
  Color _shownA = teal; // what is drawn now: it eases towards the target
  Color _shownB = violet;
  double _burst = 1; // 0 to 1 while a shockwave is travelling out

  /// Sends a ring outwards: a new song, or a station coming on air.
  void burst() {
    _burst = 0;
  }

  /// Real sound level from 0 to 1 when there is one (the microphone). Below zero
  /// means there is none, and playing shows a calm decorative pulse instead.
  double level = -1;

  double _time = 0;
  double _energy = 0;
  final _rings = <double>[0, 0.25, 0.5, 0.75];
  final _field = _makeField();
  final _noise = Random(11);

  ui.Image? _ticks;
  (double, Color)? _ticksKey;

  /// The ring of tick marks as an image, rebuilt only when the size or colour changes.
  ui.Image _tickRing(double radius, Color colour) {
    final key = (radius, colour);
    if (_ticksKey == key && _ticks != null) return _ticks!;
    _ticks?.dispose();
    const scale = 2.0;
    final span = (radius * 0.64 * 2 * scale).ceilToDouble();
    final middle = Offset(span / 2, span / 2);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * scale
      ..color = colour;
    const count = 72;
    final path = Path();
    for (var i = 0; i < count; i++) {
      final angle = i * 2 * pi / count;
      final direction = Offset(cos(angle), sin(angle));
      final inner = radius * (i % 6 == 0 ? 0.56 : 0.59) * scale;
      path.moveTo(
        middle.dx + direction.dx * inner,
        middle.dy + direction.dy * inner,
      );
      path.lineTo(
        middle.dx + direction.dx * radius * 0.63 * scale,
        middle.dy + direction.dy * radius * 0.63 * scale,
      );
    }
    canvas.drawPath(path, paint);
    _ticks = recorder.endRecording().toImageSync(span.toInt(), span.toInt());
    _ticksKey = key;
    return _ticks!;
  }

  final _glow = Paint();
  final _sweep = Paint();
  (Color, Color, bool)? _shaderKey;

  /// Rebuilds the two gradients only when the colours change.
  void _prepare(bool failed) {
    final key = (_shownA, _shownB, failed);
    if (_shaderKey == key) return;
    _shaderKey = key;
    final a = failed ? _red : _shownA;
    final b = failed ? _red : _shownB;
    final mid = Color.lerp(a, b, 0.5)!;
    final edge = Color.lerp(a, b, 0.1)!;
    _glow.shader = RadialGradient(
      colors: [mid.withValues(alpha: 0.32), mid.withValues(alpha: 0)],
    ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1));
    // The wedge covers the last 30% of a turn, ending at angle 0.
    _sweep.shader = SweepGradient(
      colors: [edge.withValues(alpha: 0), edge.withValues(alpha: 0.4)],
      stops: const [0.7, 1.0],
    ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1000));
  }

  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    _shownA = _ease(_shownA, colorA, dt);
    _shownB = _ease(_shownB, colorB, dt);
    if (_burst < 1) _burst = min(1.0, _burst + dt * 0.9);
    final target = switch (mode) {
      VisualMode.playing =>
        level >= 0
            ? 0.25 + level.clamp(0.0, 1.0) * 0.75
            : 0.6 + 0.15 * sin(_time * 2.4),
      VisualMode.connecting => 0.4,
      _ => 0.0,
    };
    _energy += (target - _energy) * min(1.0, dt * 6);
    final speed = switch (mode) {
      VisualMode.connecting => 0.8,
      VisualMode.playing => 0.3 + _energy * 0.35,
      _ => 0.0,
    };
    for (var i = 0; i < _rings.length; i++) {
      _rings[i] = (_rings[i] + dt * speed) % 1;
    }
  }

  /// A colour change fades in over about a second instead of jumping.
  Color _ease(Color from, Color to, double dt) {
    final next = Color.lerp(from, to, min(1.0, dt * 4))!;
    bool near(double a, double b) => (a - b).abs() < 0.01;
    return near(next.r, to.r) && near(next.g, to.g) && near(next.b, to.b)
        ? to
        : next;
  }

  /// False once nothing moves any more, so the last picture can simply be held.
  bool get needsFrames =>
      !((mode == VisualMode.idle || mode == VisualMode.error) &&
          _energy < 0.01 &&
          _burst >= 1) ||
      _shownA != colorA ||
      _shownB != colorB;

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final center = Offset(size.x / 2, size.y / 2);
    final radius = min(size.x, size.y) / 2;
    if (radius <= 0) return;
    final failed = mode == VisualMode.error;
    final live = mode != VisualMode.idle && !failed;
    Color tone(double t) =>
        failed ? _red : Color.lerp(_shownA, _shownB, t.clamp(0.0, 1.0))!;

    // Soft glow behind the logo. The shader is built once and only scaled.
    _prepare(failed);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(radius * (0.55 + _energy * 0.15));
    canvas.drawCircle(
      Offset.zero,
      1,
      _glow
        ..color = Color.fromRGBO(
          0,
          0,
          0,
          (0.4 + _energy * 0.6).clamp(0.0, 1.0),
        ),
    );
    canvas.restore();

    // Rings that spread outwards and fade.
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final phase in _rings) {
      final alpha = (1 - phase) * (0.12 + _energy * 0.55);
      stroke.color = tone(phase).withValues(alpha: alpha);
      canvas.drawCircle(center, radius * (0.6 + 0.4 * phase), stroke);
    }

    // Tick marks turning slowly, like an instrument bezel. The ring is drawn once
    // into an image; each frame only turns and stamps it.
    final ticks = _tickRing(radius, tone(0.2));
    final span = ticks.width / 2; // drawn at twice the size for sharpness
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(_time * (live ? 0.18 : 0.04));
    canvas.drawImageRect(
      ticks,
      Rect.fromLTWH(0, 0, ticks.width.toDouble(), ticks.height.toDouble()),
      Rect.fromCenter(center: Offset.zero, width: span, height: span),
      Paint()..color = Color.fromRGBO(0, 0, 0, live ? 0.5 : 0.22),
    );
    canvas.restore();

    // Radar sweep: a wedge only, turned by rotating the canvas, shader reused.
    if (live) {
      final angle = _time * (mode == VisualMode.connecting ? 3.2 : 1.1);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radius * 0.92),
        -2 * pi * 0.3,
        2 * pi * 0.3,
        true,
        _sweep
          ..color = Color.fromRGBO(
            0,
            0,
            0,
            (0.35 + _energy * 0.65).clamp(0.0, 1.0),
          ),
      );
      canvas.drawLine(
        Offset.zero,
        Offset(radius * 0.92, 0),
        Paint()
          ..strokeWidth = 1.5
          ..color = tone(0.1).withValues(alpha: 0.35 + _energy * 0.4),
      );
      canvas.restore();
    }

    // Equaliser bars either side, filling the width. They breathe with the energy.
    final start = radius * 0.78;
    final room = size.x / 2 - start - 4;
    if (room > 24) {
      const bars = 14;
      final step = room / bars;
      final paint = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = min(4.0, step * 0.55);
      for (var side = -1; side <= 1; side += 2) {
        for (var i = 0; i < bars; i++) {
          final fade = 1 - i / bars; // tall near the logo, short at the edge
          final wave =
              0.5 +
              0.5 *
                  sin(
                    _time * (2.2 + i * 0.37) + i * 0.9 + (side > 0 ? 1.7 : 0),
                  );
          final lift = mode == VisualMode.connecting
              ? _noise.nextDouble() * 0.4
              : wave * _energy;
          final half = (2.5 + lift * radius * 0.7 * (0.35 + 0.65 * fade)).clamp(
            2.5,
            radius,
          );
          final x = center.dx + side * (start + step * (i + 0.5));
          paint.color = tone(i / bars)
              .withValues(alpha: (live ? 0.35 + 0.55 * fade : 0.18));
          canvas.drawLine(
            Offset(x, center.dy - half),
            Offset(x, center.dy + half),
            paint,
          );
        }
      }
    }

    // Tuning static while connecting, like turning the dial between stations.
    if (mode == VisualMode.connecting) {
      final noise = Paint()..strokeWidth = 1.2;
      for (var i = 0; i < 16; i++) {
        final y = center.dy + (_noise.nextDouble() - 0.5) * radius * 1.3;
        final width = radius * (0.4 + _noise.nextDouble() * 1.4);
        final x = center.dx + (_noise.nextDouble() - 0.5) * (size.x - width);
        noise.color = tone(_noise.nextDouble())
            .withValues(alpha: 0.12 + _noise.nextDouble() * 0.3);
        canvas.drawLine(Offset(x, y), Offset(x + width, y), noise);
      }
    }

    // Shockwave.
    if (_burst < 1) {
      final wave = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1 - _burst) + 0.5
        ..color = tone(0.5).withValues(alpha: (1 - _burst) * 0.9);
      canvas.drawCircle(
        center,
        radius * (0.55 + 0.9 * Curves.easeOut.transform(_burst)),
        wave,
      );
    }

    // Particles in orbit: two batched draws, one per colour.
    final warm = <Offset>[];
    final cool = <Offset>[];
    for (var i = 0; i < _field.length; i++) {
      final dot = _field[i];
      final angle = dot.phase + _time * dot.speed * (live ? 1 : 0.1);
      final reach =
          radius *
          dot.orbit *
          (1 + 0.06 * _energy * sin(_time * 3 + dot.phase));
      (i.isEven ? warm : cool).add(
        center + Offset(cos(angle), sin(angle)) * reach,
      );
    }
    final dots = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.4;
    dots.color = tone(0.15).withValues(alpha: live ? 0.85 : 0.3);
    canvas.drawPoints(ui.PointMode.points, warm, dots);
    dots.color = tone(0.85).withValues(alpha: live ? 0.85 : 0.3);
    canvas.drawPoints(ui.PointMode.points, cool, dots);
  }
}

/// The visual as a widget. It never takes touches, so swipes pass through to the card.
class RadioVisual extends StatefulWidget {
  const RadioVisual({
    super.key,
    required this.mode,
    this.level = -1,
    this.height = 124,
    this.colors,
    this.pulse,
  });

  /// This display's two colours. Without them it uses the app's teal and violet.
  final (Color, Color)? colors;

  /// A ring is sent out each time this value changes.
  final Object? pulse;

  final VisualMode mode;
  final double level;
  final double height;

  @override
  State<RadioVisual> createState() => _RadioVisualState();
}

class _RadioVisualState extends State<RadioVisual> {
  final _game = RadioVisualGame();
  Timer? _clock;

  /// Frames per second. 30 looks smooth here and costs half of 60.
  static const _fps = 30;

  @override
  void initState() {
    super.initState();
    // Flame's own loop runs at the screen's rate, so it is paused and stepped from here.
    _game.pauseEngine();
    _apply();
    _clock = Timer.periodic(const Duration(milliseconds: 1000 ~/ _fps), (_) {
      final visible =
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
      if (visible && _game.needsFrames) _game.stepEngine(stepTime: 1 / _fps);
    });
    // One frame so the resting picture shows even when nothing is moving.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _game.stepEngine(stepTime: 1 / _fps),
    );
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(RadioVisual old) {
    super.didUpdateWidget(old);
    _apply();
    if (old.pulse != widget.pulse) _game.burst();
  }

  void _apply() {
    final colors = widget.colors ?? (teal, violet);
    _game.colorA = colors.$1;
    _game.colorB = colors.$2;
    _game.level = widget.level;
    if (_game.mode != widget.mode) {
      _game.mode = widget.mode;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Its own layer: each animation frame redraws only this, not the card around it.
    return IgnorePointer(
      child: RepaintBoundary(
        child: SizedBox(
          height: widget.height,
          child: GameWidget(game: _game),
        ),
      ),
    );
  }
}
