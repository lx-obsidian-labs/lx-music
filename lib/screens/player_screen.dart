import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/player_service.dart';
import '../theme.dart';
import '../widgets/track_artwork.dart';

class PlayerScreen extends StatelessWidget {
  final Track track;
  const PlayerScreen({super.key, required this.track});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlayerService>();
    final t = p.current ?? track;
    final pos = p.position;
    final dur = p.duration.inMilliseconds <= 0 ? const Duration(milliseconds: 1) : p.duration;
    final value = (pos.inMilliseconds / dur.inMilliseconds).clamp(0.0, 1.0);
    final isLocal = t.status == 'local';
    final width = MediaQuery.sizeOf(context).width;
    final artSize = (width - 72).clamp(220.0, 330.0).toDouble();

    return Scaffold(
      appBar: AppBar(
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('NOW PLAYING', style: TextStyle(fontSize: 10, letterSpacing: 1.8, color: LXColors.muted, fontWeight: FontWeight.w800)),
          SizedBox(height: 2),
          Text('Your listening space', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ]),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(children: [
            Container(
              width: artSize, height: artSize, padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(34),
                gradient: const LinearGradient(colors: [LXColors.electricBlue, Color(0xFF31436B), Color(0xFF171A25)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                boxShadow: [BoxShadow(color: LXColors.electricBlue.withValues(alpha: 0.20), blurRadius: 55, offset: const Offset(0, 22))]),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: Stack(fit: StackFit.expand, children: [
                  TrackArtwork(trackId: t.id, artworkPath: t.artworkPath, radius: 0),
                  DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.black.withValues(alpha: 0.04), Colors.transparent, Colors.black.withValues(alpha: 0.65)]))),
                  Positioned(top: 20, right: 22, child: Icon(Icons.graphic_eq, size: 40, color: Colors.white.withValues(alpha: 0.68))),
                  Positioned(left: 18, right: 18, bottom: 22, child: Text(t.title,
                    maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: 0.4, shadows: [Shadow(color: Colors.black87, blurRadius: 12)]))),
                ]),
              ),
            ),
            const SizedBox(height: 30),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.7)),
                const SizedBox(height: 5),
                Text(t.artistName, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: LXColors.muted, fontSize: 15, fontWeight: FontWeight.w600)),
              ])),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(color: LXColors.surface2, borderRadius: BorderRadius.circular(20), border: Border.all(color: LXColors.border)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(isLocal ? Icons.smartphone : Icons.graphic_eq, size: 13, color: LXColors.electricBlue),
                  const SizedBox(width: 5),
                  Text(isLocal ? 'ON DEVICE' : 'LX CATALOG',
                    style: const TextStyle(fontSize: 9, letterSpacing: 0.7, fontWeight: FontWeight.w900, color: LXColors.muted)),
                ]),
              ),
            ]),
            if (p.playbackError != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: LXColors.danger.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: LXColors.danger.withValues(alpha: 0.25)),
                ),
                child: Row(children: [
                  const Icon(Icons.wifi_off_rounded, color: LXColors.danger, size: 19),
                  const SizedBox(width: 10),
                  Expanded(child: Text(p.playbackError!, style: const TextStyle(color: LXColors.text, fontSize: 12))),
                  TextButton(
                    onPressed: () => p.playTrack(t),
                    child: const Text('Retry'),
                  ),
                ]),
              ),
            ],
            const SizedBox(height: 22),
            Slider(value: value.isNaN ? 0.0 : value,
              onChanged: (v) => p.seek(Duration(milliseconds: (dur.inMilliseconds * v).toInt()))),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(_fmt(pos), style: const TextStyle(color: LXColors.muted, fontSize: 11)),
              Text(_fmt(p.duration), style: const TextStyle(color: LXColors.muted, fontSize: 11, fontFeatures: [FontFeature.tabularFigures()])),
            ]),
            const SizedBox(height: 15),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconButton(iconSize: 36, tooltip: 'Previous track', onPressed: p.prev,
                icon: const Icon(Icons.skip_previous, color: LXColors.text)),
              const SizedBox(width: 22),
              Container(
                width: 68, height: 68,
                decoration: BoxDecoration(shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [LXColors.electricBlue, Color(0xFF2352B8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  boxShadow: [BoxShadow(color: LXColors.electricBlue.withValues(alpha: 0.28), blurRadius: 25, offset: const Offset(0, 9))]),
                child: IconButton(iconSize: 38, tooltip: p.playing ? 'Pause' : 'Play', onPressed: p.toggle,
                  icon: Icon(p.playing ? Icons.pause : Icons.play_arrow, color: Colors.white)),
              ),
              const SizedBox(width: 22),
              IconButton(iconSize: 36, tooltip: 'Next track', onPressed: p.next,
                icon: const Icon(Icons.skip_next, color: LXColors.text)),
            ]),
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              IconButton(
                tooltip: 'Shuffle',
                onPressed: p.toggleShuffle,
                color: p.shuffleEnabled ? LXColors.electricBlue : LXColors.muted,
                icon: const Icon(Icons.shuffle_rounded),
              ),
              PopupMenuButton<double>(
                tooltip: 'Playback speed',
                onSelected: p.setPlaybackSpeed,
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 0.5, child: Text('0.5×')),
                  PopupMenuItem(value: 0.75, child: Text('0.75×')),
                  PopupMenuItem(value: 1.0, child: Text('Normal · 1.0×')),
                  PopupMenuItem(value: 1.25, child: Text('1.25×')),
                  PopupMenuItem(value: 1.5, child: Text('1.5×')),
                  PopupMenuItem(value: 1.75, child: Text('1.75×')),
                  PopupMenuItem(value: 2.0, child: Text('2.0×')),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  child: Text('${p.playbackSpeed == 1.0 ? '1' : p.playbackSpeed.toString()}×',
                    style: const TextStyle(color: LXColors.muted, fontSize: 12, fontWeight: FontWeight.w800)),
                ),
              ),
              IconButton(
                tooltip: p.repeatMode == 0 ? 'Repeat off' : p.repeatMode == 1 ? 'Repeat all' : 'Repeat one',
                onPressed: p.cycleRepeatMode,
                color: p.repeatMode == 0 ? LXColors.muted : LXColors.electricBlue,
                icon: Stack(alignment: Alignment.center, children: [
                  const Icon(Icons.repeat_rounded),
                  if (p.repeatMode == 2)
                    const Positioned(right: -3, top: -4, child: Text('1', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900))),
                ]),
              ),
              PopupMenuButton<int>(
                tooltip: p.sleepTimerLabel,
                icon: Icon(Icons.bedtime_outlined, color: p.sleepTimerEndsAt == null ? LXColors.muted : LXColors.electricBlue),
                onSelected: (minutes) => p.setSleepTimer(minutes == 0 ? null : Duration(minutes: minutes)),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 15, child: Text('Stop after 15 minutes')),
                  PopupMenuItem(value: 30, child: Text('Stop after 30 minutes')),
                  PopupMenuItem(value: 45, child: Text('Stop after 45 minutes')),
                  PopupMenuItem(value: 60, child: Text('Stop after 1 hour')),
                  PopupMenuItem(value: 0, child: Text('Cancel timer')),
                ],
              ),
              TextButton.icon(
                onPressed: p.queue.isEmpty ? null : () => showModalBottomSheet<void>(
                  context: context,
                  backgroundColor: LXColors.surface,
                  isScrollControlled: true,
                  builder: (sheetContext) => SafeArea(
                    child: SizedBox(
                      height: MediaQuery.sizeOf(sheetContext).height * 0.55,
                      child: Column(children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 16, 12, 8),
                          child: Row(children: [
                            const Expanded(child: Text('UP NEXT', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5))),
                            TextButton.icon(
                              onPressed: p.queue.length <= 1 ? null : p.clearUpcoming,
                              icon: const Icon(Icons.clear_all_rounded, size: 17),
                              label: const Text('Clear upcoming'),
                            ),
                          ]),
                        ),
                        Expanded(child: ReorderableListView.builder(
                          buildDefaultDragHandles: false,
                          padding: const EdgeInsets.only(bottom: 12),
                          itemCount: p.queue.length,
                          onReorder: p.moveQueueItem,
                          itemBuilder: (_, i) {
                            final item = p.queue[i];
                            return ListTile(
                              key: ValueKey('queue_${item.id}_$i'),
                              leading: SizedBox(width: 46, height: 46, child: TrackArtwork(trackId: item.id, artworkPath: item.artworkPath, radius: 8)),
                              title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                              subtitle: Text(item.artistName, maxLines: 1, overflow: TextOverflow.ellipsis),
                              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                                if (i == p.index) const Icon(Icons.equalizer_rounded, color: LXColors.electricBlue),
                                IconButton(
                                  tooltip: 'Remove from queue',
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(Icons.close_rounded, size: 19),
                                  onPressed: () => p.removeQueueItem(i),
                                ),
                                ReorderableDragStartListener(
                                  index: i,
                                  child: const Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Icon(Icons.drag_handle_rounded, color: LXColors.muted),
                                  ),
                                ),
                              ]),
                              onTap: () { Navigator.pop(sheetContext); p.playTrack(item, list: p.queue, at: i); },
                            );
                          },
                        )),
                      ]),
                    ),
                  ),
                ),
                icon: const Icon(Icons.queue_music_rounded),
                label: const Text('Queue'),
              ),
            ]),
            if (p.sleepTimerEndsAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(p.sleepTimerLabel, style: const TextStyle(color: LXColors.electricBlue, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            const SizedBox(height: 26),
            Container(
              width: double.infinity, padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: LXColors.border)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.verified_user, color: LXColors.electricBlue, size: 18),
                const SizedBox(width: 10),
                Expanded(child: Text(
                  isLocal ? 'This track is playing from your device. LX Music does not upload local library files automatically.' : 'You are listening to a track in the LX Music on-device catalogue.',
                  style: const TextStyle(color: LXColors.muted, fontSize: 11, height: 1.45))),
              ]),
            ),
            const SizedBox(height: 18),
            const Text('Developed and powered by LX Obsidian Labs.', style: TextStyle(color: LXColors.muted, fontSize: 11)),
          ]),
        ),
      ),
    );
  }

  static String _fmt(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }
}
