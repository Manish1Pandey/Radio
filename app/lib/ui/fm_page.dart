import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

import '../player.dart';
import '../station.dart';
import '../theme.dart';
import 'station_tile.dart';
import 'visual.dart';

const _low = 87500;
const _high = 108000;

class FmPage extends StatefulWidget {
  const FmPage({super.key, required this.player});

  final RadioPlayer player;

  @override
  State<FmPage> createState() => _FmPageState();
}

class _FmPageState extends State<FmPage> {
  /// The frequency under the finger while the dial is being dragged.
  int? _dragging;

  RadioPlayer get player => widget.player;

  int get _khz =>
      _dragging ??
      ((player.station?.isFm ?? false)
          ? player.station!.khz!
          : player.store.frequency);

  void _tune(int khz) => player.playStation(Station.fm(khz.clamp(_low, _high)));

  @override
  Widget build(BuildContext context) {
    final khz = _khz;
    final playingFm =
        (player.station?.isFm ?? false) &&
        player.status == PlayerStatus.playing;
    final scanned = player.store.scanned;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        UnaCard(
          child: Column(
            children: [
              SizedBox(
                height: 170,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: RadioVisual(
                        mode: (player.station?.isFm ?? false)
                            ? visualModeOf(player)
                            : VisualMode.idle,
                        height: 170,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ShaderMask(
                          shaderCallback: (bounds) =>
                              accent.createShader(bounds),
                          child: Text(
                            Station.mhz(khz),
                            style: const TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 56,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFFFFFFF),
                            ),
                          ),
                        ),
                        const Text('MHz', style: TextStyle(color: muted)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _Dial(
                khz: khz,
                onDrag: (value) => setState(() => _dragging = value),
                onRelease: () {
                  final value = _dragging;
                  setState(() => _dragging = null);
                  if (value != null) _tune(value);
                },
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  UnaIconButton.outline(
                    icon: const Icon(
                      PhosphorIconsRegular.skipBack,
                      semanticLabel: 'Seek down',
                    ),
                    onPressed: playingFm
                        ? () => player.seekFm(up: false)
                        : null,
                  ),
                  UnaIconButton.ghost(
                    icon: const Icon(
                      PhosphorIconsRegular.minus,
                      semanticLabel: 'Down 0.1',
                    ),
                    onPressed: () => _tune(khz - 100),
                  ),
                  UnaIconButton(
                    icon: Icon(
                      playingFm
                          ? PhosphorIconsFill.stop
                          : PhosphorIconsFill.play,
                      semanticLabel: playingFm ? 'Stop' : 'Play',
                    ),
                    onPressed: () => playingFm ? player.stop() : _tune(khz),
                  ),
                  UnaIconButton.ghost(
                    icon: const Icon(
                      PhosphorIconsRegular.plus,
                      semanticLabel: 'Up 0.1',
                    ),
                    onPressed: () => _tune(khz + 100),
                  ),
                  UnaIconButton.outline(
                    icon: const Icon(
                      PhosphorIconsRegular.skipForward,
                      semanticLabel: 'Seek up',
                    ),
                    onPressed: playingFm ? () => player.seekFm(up: true) : null,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: UnaButton.outline(
                      onPressed: player.scanning ? null : player.scan,
                      leading: player.scanning
                          ? const UnaSpinner(size: 16)
                          : const Icon(PhosphorIconsRegular.magnifyingGlass),
                      child: Text(player.scanning ? 'Scanning' : 'Scan'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: UnaButton.outline(
                      onPressed: () => player.setSpeaker(!player.speaker),
                      leading: Icon(
                        player.speaker
                            ? PhosphorIconsRegular.speakerHigh
                            : PhosphorIconsRegular.headphones,
                      ),
                      child: Text(player.speaker ? 'Speaker' : 'Earphones'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  UnaIconButton.ghost(
                    icon: Icon(
                      player.store.isFavourite(Station.fm(khz))
                          ? PhosphorIconsFill.heart
                          : PhosphorIconsRegular.heart,
                      color: violet,
                      semanticLabel: 'Favourite',
                    ),
                    onPressed: () =>
                        player.store.toggleFavourite(Station.fm(khz)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (scanned.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'No stations saved yet. Plug in wired earphones and tap Scan.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted),
            ),
          ),
        for (final found in scanned)
          StationTile(player: player, station: Station.fm(found)),
      ],
    );
  }
}

/// A sliding tuning scale with a fixed needle.
class _Dial extends StatefulWidget {
  const _Dial({
    required this.khz,
    required this.onDrag,
    required this.onRelease,
  });

  final int khz;
  final ValueChanged<int> onDrag;
  final VoidCallback onRelease;

  @override
  State<_Dial> createState() => _DialState();
}

class _DialState extends State<_Dial> {
  static const _pixelsPerStep = 12.0;
  double _position = 0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Tuning dial',
      value: '${Station.mhz(widget.khz)} megahertz',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (_) => _position = widget.khz.toDouble(),
        onHorizontalDragUpdate: (details) {
          _position = (_position - details.delta.dx / _pixelsPerStep * 100)
              .clamp(_low.toDouble(), _high.toDouble());
          widget.onDrag((_position / 100).round() * 100);
        },
        onHorizontalDragEnd: (_) => widget.onRelease(),
        child: SizedBox(
          height: 72,
          width: double.infinity,
          child: CustomPaint(painter: _DialPainter(widget.khz, _pixelsPerStep)),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter(this.khz, this.pixelsPerStep);

  final int khz;
  final double pixelsPerStep;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.width / 2;
    final tick = Paint()..strokeWidth = 1.5;
    canvas.clipRect(Offset.zero & size);
    for (var at = _low; at <= _high; at += 100) {
      final x = middle + (at - khz) / 100 * pixelsPerStep;
      if (x < -20 || x > size.width + 20) continue;
      final major = at % 1000 == 0;
      tick.color = major ? muted : line;
      canvas.drawLine(Offset(x, 6), Offset(x, major ? 40 : 24), tick);
      if (major) {
        final label = TextPainter(
          text: TextSpan(
            text: '${at ~/ 1000}',
            style: const TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 12,
              color: muted,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        label.paint(canvas, Offset(x - label.width / 2, 46));
      }
    }
    canvas.drawRect(
      Rect.fromLTWH(middle - 1.5, 0, 3, 46),
      Paint()..shader = accent.createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) => old.khz != khz;
}
