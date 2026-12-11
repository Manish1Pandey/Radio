import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

import '../directory.dart';
import '../player.dart';
import '../station.dart';
import '../theme.dart';
import 'station_tile.dart';

class OnlinePage extends StatefulWidget {
  const OnlinePage({super.key, required this.player});

  final RadioPlayer player;

  @override
  State<OnlinePage> createState() => _OnlinePageState();
}

class _OnlinePageState extends State<OnlinePage> {
  final _directory = Directory();
  Timer? _typing;
  String _name = '';
  List<Country> _countries = const [];
  late Future<List<Station>> _stations = _search();

  String get _country => widget.player.store.country;

  Future<List<Station>> _search() =>
      _directory.search(country: _country, name: _name);

  void _reload() => setState(() {
        _stations = _search();
      });

  @override
  void initState() {
    super.initState();
    _loadCountries();
  }

  Future<void> _loadCountries() async {
    try {
      final countries = await _directory.countries();
      if (mounted) setState(() => _countries = countries);
    } catch (_) {
      // The station list below reports the connection problem.
    }
  }

  @override
  void dispose() {
    _typing?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.player.station != null && !widget.player.station!.isFm)
          _Deck(player: widget.player),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              UnaTextField(
                placeholder: const Text('Search stations'),
                onChanged: (value) {
                  _typing?.cancel();
                  _typing = Timer(const Duration(milliseconds: 500), () {
                    _name = value.trim();
                    _reload();
                  });
                },
              ),
              if (_countries.isNotEmpty) ...[
                const SizedBox(height: 8),
                UnaSelect<String>(
                  value: _country,
                  options: [
                    const UnaSelectOption(value: '', child: Text('All countries')),
                    for (final country in _countries)
                      UnaSelectOption(
                          value: country.code, child: Text(country.name)),
                  ],
                  selectedOptionBuilder: (context, code) => Text(
                    code.isEmpty
                        ? 'All countries'
                        : _countries
                            .firstWhere((c) => c.code == code,
                                orElse: () => (code: code, name: code))
                            .name,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onChanged: (code) {
                    if (code == null) return;
                    widget.player.store.country = code;
                    _reload();
                  },
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Station>>(
            future: _stations,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: UnaSpinner(size: 28));
              }
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Cannot load stations. Check your internet.',
                          style: TextStyle(color: muted)),
                      const SizedBox(height: 12),
                      UnaButton.outline(
                        onPressed: () {
                          _reload();
                          _loadCountries();
                        },
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                );
              }
              final stations = snapshot.data!;
              if (stations.isEmpty) {
                return const Center(
                  child: Text('No stations match.',
                      style: TextStyle(color: muted)),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: stations.length,
                itemBuilder: (context, index) => StationTile(
                  player: widget.player,
                  station: stations[index],
                  queue: stations,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// The station playing now, with previous and next. Swipe sideways to step.
class _Deck extends StatelessWidget {
  const _Deck({required this.player});

  final RadioPlayer player;

  @override
  Widget build(BuildContext context) {
    final station = player.station!;
    final active = player.status == PlayerStatus.playing ||
        player.status == PlayerStatus.loading;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (details) {
        final speed = details.primaryVelocity ?? 0;
        if (speed < -300) player.skipToNext();
        if (speed > 300) player.skipToPrevious();
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: UnaCard(
          child: Column(
            children: [
              ShaderMask(
                shaderCallback: (bounds) => accent.createShader(bounds),
                child: Text(
                  station.name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFFFFFF),
                  ),
                ),
              ),
              if (station.detail.isNotEmpty)
                Text(station.detail,
                    maxLines: 1, style: const TextStyle(color: muted)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  UnaIconButton.outline(
                    icon: const Icon(PhosphorIconsRegular.skipBack,
                        semanticLabel: 'Previous station'),
                    onPressed: player.skipToPrevious,
                  ),
                  UnaIconButton(
                    icon: Icon(
                      active ? PhosphorIconsFill.stop : PhosphorIconsFill.play,
                      semanticLabel: active ? 'Stop' : 'Play',
                    ),
                    onPressed: active ? player.stop : player.play,
                  ),
                  UnaIconButton.outline(
                    icon: const Icon(PhosphorIconsRegular.skipForward,
                        semanticLabel: 'Next station'),
                    onPressed: player.skipToNext,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
