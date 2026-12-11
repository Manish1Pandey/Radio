import 'dart:async';

import 'package:flutter/services.dart';

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

import '../directory.dart';
import '../player.dart';
import '../station.dart';
import '../theme.dart';
import 'station_tile.dart';
import 'visual.dart';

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
  String _order = 'clickcount';
  String? _tag; // genre filter, applied to the list already loaded
  late Future<List<Station>> _stations = _search();

  String get _country => widget.player.store.country;

  Future<List<Station>> _search() =>
      _directory.search(country: _country, name: _name, order: _order);

  void _reload() => setState(() {
    _tag = null;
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

  Widget _filters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: UnaTextField(
                  placeholder: const Text('Search stations'),
                  onChanged: (value) {
                    _typing?.cancel();
                    _typing = Timer(const Duration(milliseconds: 500), () {
                      _name = value.trim();
                      _reload();
                    });
                  },
                ),
              ),
              if (_countries.isNotEmpty) ...[
                const SizedBox(width: 8),
                SizedBox(
                  width: 150,
                  child: UnaSelect<String>(
                    value: _country,
                    options: [
                      const UnaSelectOption(
                        value: '',
                        child: Text('All countries'),
                      ),
                      for (final country in _countries)
                        UnaSelectOption(
                          value: country.code,
                          child: Text(country.name),
                        ),
                    ],
                    selectedOptionBuilder: (context, code) => Text(
                      code.isEmpty
                          ? 'All countries'
                          : _countries
                                .firstWhere(
                                  (c) => c.code == code,
                                  orElse: () => (code: code, name: code),
                                )
                                .name,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onChanged: (code) {
                      if (code == null) return;
                      widget.player.store.country = code;
                      _reload();
                    },
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          UnaSegmentedControl<String>(
            segments: const [
              UnaSegment(value: 'clickcount', label: Text('Popular')),
              UnaSegment(value: 'votes', label: Text('Top rated')),
              UnaSegment(value: 'bitrate', label: Text('Best sound')),
            ],
            value: _order,
            onChanged: (value) {
              _order = value;
              _reload();
            },
          ),
        ],
      ),
    );
  }

  Widget _genres(List<String> genres) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final genre in ['', ...genres])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () =>
                    setState(() => _tag = genre.isEmpty ? null : genre),
                child: Center(
                  child: TagChip(
                    genre.isEmpty ? 'All' : genre,
                    selected: (_tag ?? '') == genre,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _message(Widget child) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Center(child: child),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.player.station != null && !widget.player.station!.isFm)
          _Deck(player: widget.player),
        // Search, sort and genres scroll away with the list, so the list gets the room.
        Expanded(
          child: FutureBuilder<List<Station>>(
            future: _stations,
            builder: (context, snapshot) {
              final loading = snapshot.connectionState != ConnectionState.done;
              final stations = loading
                  ? const <Station>[]
                  : (snapshot.data ?? const <Station>[]);
              // The genres that most of these stations share.
              final counts = <String, int>{};
              for (final station in stations) {
                for (final tag in station.tags) {
                  counts[tag] = (counts[tag] ?? 0) + 1;
                }
              }
              final genres =
                  (counts.entries.where((e) => e.value >= 2).toList()
                        ..sort((a, b) => b.value.compareTo(a.value)))
                      .take(14)
                      .map((e) => e.key)
                      .toList();
              final shown = _tag == null
                  ? stations
                  : [
                      for (final s in stations)
                        if (s.tags.contains(_tag)) s,
                    ];
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _filters()),
                  if (genres.isNotEmpty)
                    SliverToBoxAdapter(child: _genres(genres)),
                  if (loading)
                    _message(const UnaSpinner(size: 28))
                  else if (snapshot.hasError)
                    _message(
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Cannot load stations. Check your internet.',
                            style: TextStyle(color: muted),
                          ),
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
                    )
                  else if (shown.isEmpty)
                    _message(
                      const Text(
                        'No stations match.',
                        style: TextStyle(color: muted),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      sliver: SliverList.builder(
                        itemCount: shown.length,
                        itemBuilder: (context, index) => StationTile(
                          player: widget.player,
                          station: shown[index],
                          queue: shown,
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// The station playing now. It replaces the bottom bar on this tab.
/// Swipe sideways to step.
class _Deck extends StatelessWidget {
  const _Deck({required this.player});

  final RadioPlayer player;

  @override
  Widget build(BuildContext context) {
    final station = player.station!;
    final active =
        player.status == PlayerStatus.playing ||
        player.status == PlayerStatus.loading;
    final song = player.nowPlaying;
    final facts = [
      if (station.meta.isNotEmpty) station.meta,
      if (station.votes > 0) '${station.votes} votes',
    ].join(' · ');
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 132,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: RadioVisual(
                        mode: visualModeOf(player),
                        height: 132,
                        seed: station.id,
                        pulse: '${station.id}|${player.nowPlaying}',
                      ),
                    ),
                    StationLogo(station: station, size: 68),
                  ],
                ),
              ),
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: [
                    stationColors(station.id).$1,
                    stationColors(station.id).$2,
                  ],
                ).createShader(bounds),
                child: Text(
                  station.name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFFFFFF),
                  ),
                ),
              ),
              if (station.detail.isNotEmpty)
                Text(
                  station.detail,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: muted),
                ),
              if (facts.isNotEmpty)
                Text(
                  facts,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
              if (player.error != null ||
                  player.status == PlayerStatus.loading) ...[
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    player.error ?? 'Connecting…',
                    style: TextStyle(
                      color: player.error == null
                          ? muted
                          : const Color(0xFFFF8A8A),
                    ),
                  ),
                ),
              ],
              if (song != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      PhosphorIconsFill.musicNotes,
                      color: teal,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          song,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (station.tags.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  station.tags.take(4).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: teal, fontSize: 12),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  UnaIconButton.ghost(
                    icon: Icon(
                      player.speaker
                          ? PhosphorIconsFill.speakerHigh
                          : PhosphorIconsRegular.headphones,
                      semanticLabel: player.speaker
                          ? 'Playing on speaker. Switch to earphones'
                          : 'Switch to speaker',
                    ),
                    onPressed: () => player.setSpeaker(!player.speaker),
                  ),
                  UnaIconButton.outline(
                    icon: const Icon(
                      PhosphorIconsRegular.skipBack,
                      semanticLabel: 'Previous station',
                    ),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      player.skipToPrevious();
                    },
                  ),
                  UnaIconButton(
                    icon: Icon(
                      active ? PhosphorIconsFill.stop : PhosphorIconsFill.play,
                      semanticLabel: active ? 'Stop' : 'Play',
                    ),
                    onPressed: active ? player.stop : player.play,
                  ),
                  UnaIconButton.outline(
                    icon: const Icon(
                      PhosphorIconsRegular.skipForward,
                      semanticLabel: 'Next station',
                    ),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      player.skipToNext();
                    },
                  ),
                  UnaIconButton.ghost(
                    icon: Icon(
                      player.store.isFavourite(station)
                          ? PhosphorIconsFill.heart
                          : PhosphorIconsRegular.heart,
                      color: player.store.isFavourite(station) ? violet : muted,
                      semanticLabel: 'Favourite',
                    ),
                    onPressed: () => player.store.toggleFavourite(station),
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
