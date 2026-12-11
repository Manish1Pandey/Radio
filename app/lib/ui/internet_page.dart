import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

import '../internet/internet.dart';
import '../store.dart';
import '../theme.dart';

class InternetPage extends StatefulWidget {
  const InternetPage({super.key, required this.internet, required this.store});

  final Internet internet;
  final Store store;

  @override
  State<InternetPage> createState() => _InternetPageState();
}

class _InternetPageState extends State<InternetPage> {
  late final _channel = TextEditingController(
    text: '${widget.store.nearbyChannel}',
  );
  late final _name = TextEditingController(text: widget.store.nearbyName);
  final _search = TextEditingController();

  Internet get internet => widget.internet;

  @override
  void initState() {
    super.initState();
    internet.startFinding();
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
      setState(() => internet.error = 'Choose a channel number from 1 to 999.');
      return;
    }
    widget.store.nearbyChannel = number;
    widget.store.nearbyName = _name.text.trim();
    internet.broadcast(
      channel: number,
      name: _name.text.trim().isEmpty ? 'Guest' : _name.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!internet.available) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Internet broadcast is not set up in this build. '
            'Build the app with the address of your Radio server.',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted),
          ),
        ),
      );
    }
    final wanted = int.tryParse(_search.text.trim());
    final channels = [
      for (final channel in internet.channels)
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
                internet.live ? 'You are live' : 'Broadcast',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                internet.live
                    ? 'Channel ${internet.liveChannel} · '
                          '${internet.listeners} listening'
                    : 'Talk to anyone, anywhere, over the internet.',
                style: const TextStyle(color: muted),
              ),
              const SizedBox(height: 12),
              if (internet.live)
                UnaButton.destructive(
                  onPressed: internet.stopBroadcast,
                  leading: const Icon(PhosphorIconsFill.stop),
                  child: const Text('Stop broadcast'),
                )
              else ...[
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
        const Text(
          'On air now',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        UnaTextField(
          controller: _search,
          placeholder: const Text('Go to channel number'),
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        if (internet.error != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                internet.error!,
                style: const TextStyle(color: Color(0xFFFF8A8A)),
              ),
            ),
          ),
        if (internet.notice != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                internet.notice!,
                style: const TextStyle(color: teal),
              ),
            ),
          ),
        if (channels.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              wanted == null
                  ? 'Nobody is on air right now.'
                  : 'Channel $wanted is not on air.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted),
            ),
          ),
        for (final channel in channels)
          UnaListTile(
            title: Text('Channel ${channel.number}'),
            subtitle: Text(
              [
                if (channel.name.isNotEmpty) channel.name,
                '${channel.listeners} listening',
              ].join(' · '),
            ),
            leading: Icon(
              PhosphorIconsRegular.globe,
              color: internet.tuned?.number == channel.number ? teal : muted,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                UnaIconButton.ghost(
                  icon: const Icon(
                    PhosphorIconsRegular.flag,
                    semanticLabel: 'Report this channel',
                  ),
                  onPressed: () => internet.report(channel),
                ),
                UnaIconButton.ghost(
                  icon: const Icon(
                    PhosphorIconsRegular.prohibit,
                    semanticLabel: 'Block this broadcaster',
                  ),
                  onPressed: () => internet.block(channel),
                ),
                UnaIconButton(
                  icon: Icon(
                    internet.tuned?.number == channel.number
                        ? PhosphorIconsFill.stop
                        : PhosphorIconsFill.play,
                    semanticLabel: internet.tuned?.number == channel.number
                        ? 'Stop listening'
                        : 'Listen to channel ${channel.number}',
                  ),
                  onPressed: () => internet.tuned?.number == channel.number
                      ? internet.stopListening()
                      : internet.listen(channel),
                ),
              ],
            ),
            selected: internet.tuned?.number == channel.number,
          ),
      ],
    );
  }
}
