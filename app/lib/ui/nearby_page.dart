import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

import '../nearby/nearby.dart';
import '../store.dart';
import '../theme.dart';
import 'visual.dart';

class NearbyPage extends StatefulWidget {
  const NearbyPage({super.key, required this.nearby, required this.store});

  final Nearby nearby;
  final Store store;

  @override
  State<NearbyPage> createState() => _NearbyPageState();
}

class _NearbyPageState extends State<NearbyPage> {
  late final _channel = TextEditingController(
    text: '${widget.store.nearbyChannel}',
  );
  late final _name = TextEditingController(text: widget.store.nearbyName);
  final _search = TextEditingController();

  Nearby get nearby => widget.nearby;

  @override
  void initState() {
    super.initState();
    nearby.startFinding();
  }

  @override
  void dispose() {
    _channel.dispose();
    _name.dispose();
    _search.dispose();
    super.dispose();
  }

  void _goLive() {
    final number = int.tryParse(_channel.text.trim());
    if (number == null || number < 1 || number > 999) {
      setState(() => nearby.error = 'Choose a channel number from 1 to 999.');
      return;
    }
    widget.store.nearbyChannel = number;
    widget.store.nearbyName = _name.text.trim();
    nearby.broadcast(
      channel: number,
      name: _name.text.trim().isEmpty ? 'Guest' : _name.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wanted = int.tryParse(_search.text.trim());
    final channels = [
      for (final channel in nearby.channels)
        if (wanted == null || channel.number == wanted) channel,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        UnaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                nearby.live ? 'You are live' : 'Broadcast',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                nearby.live
                    ? 'Channel ${nearby.liveChannel} · '
                          '${nearby.listeners} listening'
                    : 'Talk to phones on the same Wi-Fi or hotspot. '
                          'No internet needed.',
                style: const TextStyle(color: muted),
              ),
              const SizedBox(height: 12),
              if (nearby.live) ...[
                RadioVisual(
                  mode: VisualMode.playing,
                  level: nearby.level,
                  height: 130,
                ),
                _Meter(level: nearby.level),
                const SizedBox(height: 12),
                UnaButton.destructive(
                  onPressed: nearby.stopBroadcast,
                  leading: const Icon(PhosphorIconsFill.stop),
                  child: const Text('Stop broadcast'),
                ),
              ] else ...[
                Row(
                  children: [
                    SizedBox(
                      width: 96,
                      child: UnaTextField(
                        controller: _channel,
                        placeholder: const Text('Channel'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: UnaTextField(
                        controller: _name,
                        placeholder: const Text('Your name'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                UnaButton(
                  onPressed: _goLive,
                  leading: const Icon(PhosphorIconsFill.microphone),
                  child: const Text('Go live'),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Broadcasts nearby',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            if (nearby.finding) const UnaSpinner(size: 16),
            UnaIconButton.ghost(
              icon: const Icon(
                PhosphorIconsRegular.arrowClockwise,
                semanticLabel: 'Look again',
              ),
              onPressed: nearby.refresh,
            ),
          ],
        ),
        const SizedBox(height: 8),
        UnaTextField(
          controller: _search,
          placeholder: const Text('Go to channel number'),
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        if (nearby.error != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                nearby.error!,
                style: const TextStyle(color: Color(0xFFFF8A8A)),
              ),
            ),
          ),
        if (channels.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              wanted == null
                  ? 'No broadcasts found. Join the same Wi-Fi or hotspot as '
                        'the broadcaster.'
                  : 'Channel $wanted is not live on this network.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted),
            ),
          ),
        for (final channel in channels)
          UnaListTile(
            title: Text('Channel ${channel.number}'),
            subtitle: channel.name.isEmpty ? null : Text(channel.name),
            leading: Icon(
              PhosphorIconsRegular.broadcast,
              color: nearby.tuned?.key == channel.key ? teal : muted,
            ),
            trailing: UnaIconButton(
              icon: Icon(
                nearby.tuned?.key == channel.key
                    ? PhosphorIconsFill.stop
                    : PhosphorIconsFill.play,
                semanticLabel: nearby.tuned?.key == channel.key
                    ? 'Stop listening'
                    : 'Listen to channel ${channel.number}',
              ),
              onPressed: () => nearby.tuned?.key == channel.key
                  ? nearby.stopListening()
                  : nearby.listen(channel),
            ),
            selected: nearby.tuned?.key == channel.key,
          ),
      ],
    );
  }
}

/// A bar that follows the microphone level.
class _Meter extends StatelessWidget {
  const _Meter({required this.level});

  final double level;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Microphone level',
      child: Container(
        height: 10,
        decoration: BoxDecoration(
          color: line,
          borderRadius: BorderRadius.circular(5),
        ),
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: level.clamp(0.02, 1.0),
          child: Container(
            decoration: BoxDecoration(
              gradient: accent,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ),
      ),
    );
  }
}
