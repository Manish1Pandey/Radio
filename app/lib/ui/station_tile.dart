import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

import '../player.dart';
import '../station.dart';
import '../theme.dart';
import 'visual.dart';

/// The station's logo, or a plain icon when it has none or it cannot load.
class StationLogo extends StatelessWidget {
  const StationLogo({super.key, required this.station, this.size = 44});

  final Station station;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: line,
      alignment: Alignment.center,
      child: Icon(
        station.isFm ? PhosphorIconsRegular.radio : PhosphorIconsRegular.globe,
        color: muted,
        size: size * 0.5,
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.22),
      child: SizedBox(
        width: size,
        height: size,
        child: station.logo.isEmpty
            ? fallback
            : Image.network(
                station.logo,
                fit: BoxFit.cover,
                cacheWidth: (size * 3).round(),
                errorBuilder: (_, _, _) => fallback,
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : fallback,
              ),
      ),
    );
  }
}

/// A small outlined label, for genres and sound quality.
class TagChip extends StatelessWidget {
  const TagChip(this.text, {super.key, this.selected = false});

  final String text;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: selected ? teal : null,
        border: Border.all(color: selected ? teal : line),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: TextStyle(
          fontSize: 12,
          color: selected ? background : muted,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}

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
    final lines = [
      if (station.detail.isNotEmpty) station.detail,
      if (station.meta.isNotEmpty) station.meta,
    ];
    return UnaListTile(
      title: Text(station.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: lines.isEmpty && station.tags.isEmpty
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final text in lines)
                  Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (station.tags.isNotEmpty)
                  Text(
                    station.tags.take(3).join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: teal, fontSize: 12),
                  ),
              ],
            ),
      leading: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          border: Border.all(
            color: current
                ? stationColors(station.id).$1
                : const Color(0x00000000),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: StationLogo(station: station),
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
      onTap: () {
        HapticFeedback.selectionClick();
        player.playStation(station, queue: queue);
      },
    );
  }
}
