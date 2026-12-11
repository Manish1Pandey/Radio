import 'package:audio_service/audio_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

import 'internet/internet.dart';
import 'nearby/nearby.dart';
import 'player.dart';
import 'store.dart';
import 'theme.dart';
import 'ui/fm_page.dart';
import 'ui/internet_page.dart';
import 'ui/nearby_page.dart';
import 'ui/online_page.dart';
import 'ui/palette.dart';
import 'ui/station_tile.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = Store(await SharedPreferences.getInstance());
  await LogoPalette.instance.restore();
  LogoPalette.instance.prefetch(store.favourites);
  final player = await AudioService.init(
    builder: () => RadioPlayer(store),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'in.radio.radio.playback',
      androidNotificationChannelName: 'Radio playback',
      androidNotificationOngoing: true,
    ),
  );
  final nearby = Nearby();
  final internet = Internet(store);
  // Only one thing plays at a time.
  nearby.onStart = () {
    player.stop();
    internet.stopAll();
  };
  internet.onStart = () {
    player.stop();
    nearby.stopAll();
  };
  player.onStart = () {
    nearby.stopAll();
    internet.stopAll();
  };
  runApp(RadioApp(player: player, nearby: nearby, internet: internet));
}

class RadioApp extends StatelessWidget {
  const RadioApp({
    super.key,
    required this.player,
    required this.nearby,
    required this.internet,
  });

  final RadioPlayer player;
  final Nearby nearby;
  final Internet internet;

  @override
  Widget build(BuildContext context) {
    return UnaApp(
      title: 'Radio',
      theme: radioTheme(),
      darkTheme: radioTheme(),
      home: Home(player: player, nearby: nearby, internet: internet),
    );
  }
}

class Home extends StatefulWidget {
  const Home({
    super.key,
    required this.player,
    required this.nearby,
    required this.internet,
  });

  final RadioPlayer player;
  final Nearby nearby;
  final Internet internet;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final player = widget.player;
    return UnaScaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            player,
            player.store,
            widget.nearby,
            widget.internet,
            LogoPalette.instance,
          ]),
          builder: (context, _) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: UnaSegmentedControl<int>(
                  segments: const [
                    UnaSegment(value: 0, label: Text('Online')),
                    UnaSegment(value: 1, label: Text('FM')),
                    UnaSegment(value: 2, label: Text('Saved')),
                    UnaSegment(value: 3, label: Text('Nearby')),
                    UnaSegment(value: 4, label: Text('Internet')),
                  ],
                  value: _tab,
                  onChanged: (value) => setState(() => _tab = value),
                ),
              ),
              Expanded(
                // Kept alive so the online search survives tab changes.
                child: IndexedStack(
                  index: _tab,
                  // Tabs you cannot see stop animating, so spinners there cost nothing.
                  children: [
                    for (final (index, page) in [
                      OnlinePage(player: player),
                      FmPage(player: player),
                      _Favourites(player: player),
                      NearbyPage(nearby: widget.nearby, store: player.store),
                      InternetPage(
                        internet: widget.internet,
                        store: player.store,
                      ),
                    ].indexed)
                      TickerMode(enabled: index == _tab, child: page),
                  ],
                ),
              ),
              // The Online tab has its own player card, so the bar would repeat it.
              if ((player.station != null || player.error != null) &&
                  !(_tab == 0 && player.station?.isFm == false))
                _NowPlaying(player: player),
            ],
          ),
        ),
      ),
    );
  }
}

class _Favourites extends StatelessWidget {
  const _Favourites({required this.player});

  final RadioPlayer player;

  @override
  Widget build(BuildContext context) {
    final favourites = player.store.favourites;
    if (favourites.isEmpty) {
      return const Center(
        child: Text(
          'Tap the heart on a station to keep it here.',
          style: TextStyle(color: muted),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        for (final station in favourites)
          StationTile(player: player, station: station, queue: favourites),
      ],
    );
  }
}

class _NowPlaying extends StatelessWidget {
  const _NowPlaying({required this.player});

  final RadioPlayer player;

  @override
  Widget build(BuildContext context) {
    final station = player.station;
    final active =
        player.status == PlayerStatus.playing ||
        player.status == PlayerStatus.loading;
    final state = switch (player.status) {
      PlayerStatus.loading => 'Connecting…',
      PlayerStatus.playing => player.scanning ? 'Scanning…' : 'Playing',
      _ => 'Stopped',
    };
    return Padding(
      padding: const EdgeInsets.all(12),
      child: UnaCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    station?.title ?? 'Radio',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      player.error ?? player.nowPlaying ?? state,
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: 13,
                        color: player.error == null
                            ? muted
                            : const Color(0xFFFF8A8A),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (station != null) ...[
              UnaIconButton.outline(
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
              const SizedBox(width: 8),
              UnaIconButton(
                icon: Icon(
                  active ? PhosphorIconsFill.stop : PhosphorIconsFill.play,
                  semanticLabel: active ? 'Stop' : 'Play',
                ),
                onPressed: active ? player.stop : player.play,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
