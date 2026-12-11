import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

import '../player.dart';
import '../station.dart';
import '../theme.dart';

class StationTile extends StatelessWidget {
  const StationTile({
    super.key,
    required this.player,
    required this.station,
    this.queue,
  });

  final RadioPlayer player;
  final Station station;

  /// The list this tile belongs to, so next and previous follow it.
  final List<Station>? queue;

  @override
  Widget build(BuildContext context) {
    final current = player.station?.id == station.id;
    final saved = player.store.isFavourite(station);
    return UnaListTile(
      title: Text(station.title),
      subtitle: station.detail.isEmpty ? null : Text(station.detail, maxLines: 1),
      leading: Icon(
        station.isFm ? PhosphorIconsRegular.radio : PhosphorIconsRegular.globe,
        color: current ? teal : muted,
      ),
      trailing: UnaIconButton.ghost(
        icon: Icon(
          saved ? PhosphorIconsFill.heart : PhosphorIconsRegular.heart,
          color: saved ? violet : muted,
          semanticLabel: saved ? 'Remove favourite' : 'Add favourite',
        ),
        onPressed: () => player.store.toggleFavourite(station),
      ),
      selected: current,
      onTap: () => player.playStation(station, queue: queue),
    );
  }
}
