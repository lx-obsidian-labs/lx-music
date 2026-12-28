import 'package:flutter/material.dart';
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
    final dur = p.duration.inMilliseconds <= 0 ? const Duration(milliseconds: 1) : p.duration;
    final value = (pos.inMilliseconds / dur.inMilliseconds).clamp(0.0, 1.0);
    final isLocal = t.status == 'local';
    final width = MediaQuery.sizeOf(context).width;
    final artSize = (width - 72).clamp(220.0, 330.0);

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
              width: artSize, height: artSize, padding: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(34),
                gradient: const LinearGradient(colors: [LXColors.electricBlue, Color(0xFF31436B), Color(0xFF171A25)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                boxShadow: [BoxShadow(color: LXColors.electricBlue.withValues(alpha: 0.16), blurRadius: 55, offset: const Offset(0, 22))]),
              child: Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(33),
                  gradient: const LinearGradient(colors: [Color(0xFF202B45), Color(0xFF111520)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
                child: Stack(alignment: Alignment.center, children: [
                  Positioned(top: 22, right: 24, child: Icon(Icons.graphic_eq_rounded, size: 42, color: Colors.white.withValues(alpha: 0.10))),
                  Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.album_rounded, size: 118, color: Color(0xFFB9C9EF)),
                    const SizedBox(height: 18),
                    Padding(padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Text(t.title.toUpperCase(), maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.2))),
                  ]),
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
                  Icon(isLocal ? Icons.phone_android_rounded : Icons.waves_rounded, size: 13, color: LXColors.electricBlue),
                  const SizedBox(width: 5),
                  Text(isLocal ? 'ON DEVICE' : 'LX CATALOG',
                    style: const TextStyle(fontSize: 9, letterSpacing: 0.7, fontWeight: FontWeight.w900, color: LXColors.muted)),
                ]),
              ),
            ]),
            const SizedBox(height: 22),
            Slider(value: value.isNaN ? 0.0 : value,
              onChanged: (v) => p.seek(Duration(milliseconds: (dur.inMilliseconds * v).toInt()))),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(_fmt(pos), style: const TextStyle(color: LXColors.muted, fontSize: 11, fontFeatures: [FontFeature.tabularFigures()])),
              Text(_fmt(p.duration), style: const TextStyle(color: LXColors.muted, fontSize: 11, fontFeatures: [FontFeature.tabularFigures()])),
            ]),
            const SizedBox(height: 15),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconButton(iconSize: 36, tooltip: 'Previous track', onPressed: p.prev,
                icon: const Icon(Icons.skip_previous_rounded, color: LXColors.text)),
              const SizedBox(width: 22),
              Container(
                width: 68, height: 68,
                decoration: BoxDecoration(shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [LXColors.electricBlue, Color(0xFF2352B8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  boxShadow: [BoxShadow(color: LXColors.electricBlue.withValues(alpha: 0.28), blurRadius: 25, offset: const Offset(0, 9))]),
                child: IconButton(iconSize: 38, tooltip: p.playing ? 'Pause' : 'Play', onPressed: p.toggle,
                  icon: Icon(p.playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white)),
              ),
              const SizedBox(width: 22),
              IconButton(iconSize: 36, tooltip: 'Next track', onPressed: p.next,
                icon: const Icon(Icons.skip_next_rounded, color: LXColors.text)),
            ]),
            const SizedBox(height: 26),
            Container(
              width: double.infinity, padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: LXColors.border)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.shield_outlined, color: LXColors.electricBlue, size: 18),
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
