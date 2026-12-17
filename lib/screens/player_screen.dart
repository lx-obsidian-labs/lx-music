import 'package:flutter/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/player_service.dart';
import '../theme.dart';

class PlayerScreen extends StatelessWidget {
  final Track track;
  const PlayerScreen({super.key, required this.track});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlayerService>();
    final t = p.current ?? track;
    final pos = p.position;
    final dur = p.duration.inMilliseconds == 0 ? const Duration(milliseconds: 1) : p.duration;
    final value = (pos.inMilliseconds / dur.inMilliseconds).clamp(0.0, 1.0);
    final isLocal = t.status == 'local';
    return Scaffold(
      appBar: AppBar(title: const Text('Now playing')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(32), gradient: const LinearGradient(colors: [Color(0xFF2E6BFF), Color(0xFF121826)])),
              child: const Icon(Icons.album_rounded, size: 140, color: Colors.white70),
            ),
            const SizedBox(height: 28),
            Text(t.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(t.artistName, style: const TextStyle(color: LXColors.muted, fontSize: 16)),
            const SizedBox(height: 6),
            Text(
              isLocal ? 'Local device file · Not uploaded' : 'Artist profile: ${(t.artistProfileId.length > 8 ? t.artistProfileId.substring(0, 8) : t.artistProfileId)}… · ${t.status}',
              style: const TextStyle(color: LXColors.muted, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Slider(
              value: value.isNaN ? 0.0 : value,
              onChanged: (v) {
                final ms = (dur.inMilliseconds * v).toInt();
                p.seek(Duration(milliseconds: ms));
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_fmt(pos), style: const TextStyle(color: LXColors.muted, fontSize: 12)),
                Text(_fmt(p.duration == Duration.zero ? Duration.zero : p.duration), style: const TextStyle(color: LXColors.muted, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(iconSize: 36, tooltip: 'Previous', onPressed: p.prev, icon: const Icon(Icons.skip_previous_rounded)),
                const SizedBox(width: 12),
                Container(
                  decoration: const BoxDecoration(color: LXColors.electricBlue, shape: BoxShape.circle),
                  child: IconButton(iconSize: 40, tooltip: p.playing ? 'Pause' : 'Play', onPressed: p.toggle, icon: Icon(p.playing ? Icons.pause : Icons.play_arrow, color: Colors.white)),
                ),
                const SizedBox(width: 12),
                IconButton(iconSize: 36, tooltip: 'Next', onPressed: p.next, icon: const Icon(Icons.skip_next_rounded)),
              ],
            ),
            const Spacer(),
            const Text('LX Music · Developed and powered by LX Obsidian Labs.', style: TextStyle(color: LXColors.muted, fontSize: 12), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  static String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
