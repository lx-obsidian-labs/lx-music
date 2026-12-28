import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../state/app_state.dart';
import '../services/player_service.dart';
import '../theme.dart';
import '../widgets/track_artwork.dart';
import 'upload_screen.dart';
import 'player_screen.dart';

class StudioScreen extends StatelessWidget {
  final PlayerService player;
  const StudioScreen({super.key, required this.player});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final user = app.currentUser;
    if (user == null) return const SizedBox.shrink();
    return Scaffold(
      appBar: AppBar(title: const Text('Creator studio'), actions: [
        IconButton(tooltip: 'Refresh studio', onPressed: app.refresh, icon: const Icon(PhosphorIcons.arrowsClockwise())),
      ]),
      body: RefreshIndicator(
        onRefresh: app.refresh,
        child: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 30), children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF1D3974), Color(0xFF101725), Color(0xFF101116)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: LXColors.electricBlue.withValues(alpha: .38)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Container(width: 42, height: 42, decoration: BoxDecoration(color: LXColors.electricBlue.withValues(alpha: .2), borderRadius: BorderRadius.circular(14)), child: const Icon(PhosphorIcons.waveform(PhosphorIconsStyle.fill), color: Color(0xFF9DBAFF))), const Spacer(), const Text('LX CREATOR TOOLS', style: TextStyle(color: Color(0xFF9DBAFF), fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w800))]),
              const SizedBox(height: 22),
              Text('Your sound.\nYour stage.', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 32)),
              const SizedBox(height: 8),
              Text('Welcome back, ${user.displayName}. Manage your releases and track your catalog from one place.', style: const TextStyle(color: Color(0xFFB9C4D9), height: 1.45)),
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => UploadScreen(onPublished: app.refresh))), icon: const Icon(PhosphorIcons.uploadSimple(PhosphorIconsStyle.bold)), label: const Text('Publish a release'))),
            ]),
          ),
          const SizedBox(height: 22),
          FutureBuilder<Map<String, int>>(
            future: app.myStats(),
            builder: (context, snapshot) {
              final stats = snapshot.data ?? {};
              return Row(children: [
                _Metric(label: 'RELEASES', value: '${stats['tracks'] ?? app.myTracks.length}', icon: PhosphorIcons.disc()),
                const SizedBox(width: 9),
                _Metric(label: 'PLAYS', value: '${stats['plays'] ?? 0}', icon: PhosphorIcons.playCircle()),
                const SizedBox(width: 9),
                _Metric(label: 'LIKES', value: '${stats['likes'] ?? 0}', icon: PhosphorIcons.heart()),
              ]);
            },
          ),
          const SizedBox(height: 26),
          Row(children: [Text('Your catalog', style: Theme.of(context).textTheme.titleLarge), const Spacer(), Text('${app.myTracks.length} tracks', style: const TextStyle(color: LXColors.muted, fontSize: 12))]),
          const SizedBox(height: 10),
          if (app.myTracks.isEmpty)
            Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: LXColors.border)), child: const Column(children: [Icon(PhosphorIcons.vinylRecord(), color: LXColors.muted, size: 38), SizedBox(height: 10), Text('Your first release starts here', style: TextStyle(fontWeight: FontWeight.w700)), SizedBox(height: 5), Text('Publish music you own or are licensed to distribute. Your releases will appear here.', textAlign: TextAlign.center, style: TextStyle(color: LXColors.muted, fontSize: 12, height: 1.4))]))
          else
            ...app.myTracks.map((t) => Container(
              margin: const EdgeInsets.only(bottom: 9),
              decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: LXColors.border)),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                leading: SizedBox(width: 52, height: 52, child: TrackArtwork(trackId: t.id, artworkPath: t.artworkPath, radius: 12, compact: true)),
                title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${t.status.toUpperCase()}  ·  ${t.artistName}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: LXColors.muted, fontSize: 11)),
                trailing: IconButton(tooltip: 'Play release', onPressed: () { player.playTrack(t, list: app.myTracks, at: app.myTracks.indexOf(t)); Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: player, child: PlayerScreen(track: t)))); }, icon: const Icon(PhosphorIcons.playCircle(PhosphorIconsStyle.fill), color: LXColors.electricBlue, size: 27)),
              ),
            )),
          const SizedBox(height: 18),
          Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: LXColors.border)), child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(PhosphorIcons.info(), color: LXColors.muted, size: 20), SizedBox(width: 10), Expanded(child: Text('Studio analytics reflect the app’s current local catalog and recorded activity. Advanced audience analytics, scheduled releases and remote distribution are not connected yet.', style: TextStyle(color: LXColors.muted, fontSize: 12, height: 1.45)))])),
        ]),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _Metric({required this.label, required this.value, required this.icon});
  @override
  Widget build(BuildContext context) => Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 9), decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: LXColors.border)), child: Column(children: [Icon(icon, color: LXColors.electricBlue, size: 20), const SizedBox(height: 9), Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(label, style: const TextStyle(color: LXColors.muted, fontSize: 9, letterSpacing: 1, fontWeight: FontWeight.w800))])));
}
