import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../services/player_service.dart';
import '../theme.dart';
import 'player_screen.dart';
import 'auth_screen.dart';
import '../widgets/track_artwork.dart';
import 'settings_screen.dart';
import 'studio_screen.dart';

class ProfileScreen extends StatefulWidget {
  final PlayerService player;
  const ProfileScreen({super.key, required this.player});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _gridView = true;

  Widget _trackCard(BuildContext context, AppState app, dynamic track, {bool compact = false}) {
    return InkWell(
      borderRadius: BorderRadius.circular(17),
      onTap: () {
        widget.player.playTrack(track, list: app.myTracks, at: app.myTracks.indexOf(track));
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: widget.player, child: PlayerScreen(track: track))));
      },
      child: Container(
        padding: EdgeInsets.all(compact ? 9 : 11),
        decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: LXColors.border)),
        child: compact ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: SizedBox(width: double.infinity, child: TrackArtwork(trackId: track.id, artworkPath: track.artworkPath, radius: 12))),
          const SizedBox(height: 9),
          Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 3),
          Text(track.status.toUpperCase(), maxLines: 1, style: const TextStyle(color: LXColors.muted, fontSize: 9, letterSpacing: .7, fontWeight: FontWeight.w700)),
        ]) : Row(children: [
          SizedBox(width: 54, height: 54, child: TrackArtwork(trackId: track.id, artworkPath: track.artworkPath, radius: 12, compact: true)),
          const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)), Text('${track.artistName} · ${track.status}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: LXColors.muted, fontSize: 11))])),
          IconButton(onPressed: () { widget.player.playTrack(track, list: app.myTracks, at: app.myTracks.indexOf(track)); Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: widget.player, child: PlayerScreen(track: track)))); }, icon: const Icon(PhosphorIcons.playCircle(PhosphorIconsStyle.fill), color: LXColors.electricBlue)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final u = app.currentUser;
    if (u == null) return const SizedBox.shrink();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(tooltip: 'Settings', icon: const Icon(PhosphorIcons.gearSix()), onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: widget.player, child: const SettingsScreen())))),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  backgroundColor: LXColors.surface,
                  title: const Text('Sign out?'),
                  content: const Text('You can sign back in anytime. Your uploads and playlists stay saved on this device.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                    ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sign out')),
                  ],
                ),
              );
              if (confirm == true) {
                await app.logout();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const AuthScreen()), (_) => false);
                }
              }
            },
          ),
        ],
      ),
      body: FutureBuilder<Map<String, int>>(
        future: app.myStats(),
        builder: (c, s) {
          final stats = s.data ?? {};
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  const CircleAvatar(radius: 34, backgroundColor: LXColors.surface2, child: Icon(Icons.person, size: 38, color: LXColors.muted)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(u.displayName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                        Text('@${u.username} · ${u.isArtist ? "Artist / Creator" : "Listener"}', style: const TextStyle(color: LXColors.muted)),
                        const SizedBox(height: 4),
                        const Text('Owned-music only. Developed and powered by LX Obsidian Labs.', style: TextStyle(color: LXColors.muted, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(children: [
                _Stat(label: 'Tracks', value: '${stats['tracks'] ?? 0}'),
                _Stat(label: 'Plays', value: '${stats['plays'] ?? 0}'),
                _Stat(label: 'Followers', value: '${stats['followers'] ?? 0}'),
                _Stat(label: 'Likes', value: '${stats['likes'] ?? 0}'),
              ]),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: OutlinedButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => StudioScreen(player: widget.player))), icon: const Icon(PhosphorIcons.waveform()), label: const Text('Creator studio'))),
                const SizedBox(width: 9),
                Expanded(child: OutlinedButton.icon(onPressed: () => _createPlaylist(context, app), icon: const Icon(PhosphorIcons.playlist()), label: const Text('New playlist'))),
              ]),
              const SizedBox(height: 20),
              Row(children: [
                const Expanded(child: Text('Your uploads', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18))),
                IconButton(tooltip: 'Grid view', onPressed: () => setState(() => _gridView = true), icon: Icon(PhosphorIcons.squaresFour(PhosphorIconsStyle.fill), color: _gridView ? LXColors.electricBlue : LXColors.muted)),
                IconButton(tooltip: 'List view', onPressed: () => setState(() => _gridView = false), icon: Icon(PhosphorIcons.list(), color: !_gridView ? LXColors.electricBlue : LXColors.muted)),
              ]),
              const SizedBox(height: 10),
              if (app.myTracks.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: LXColors.border)),
                  child: const Column(children: [Icon(PhosphorIcons.musicNotesSimple(), size: 34, color: LXColors.muted), SizedBox(height: 9), Text('Your releases will appear here', style: TextStyle(fontWeight: FontWeight.w700)), SizedBox(height: 4), Text('Open Creator Studio to publish your first track.', textAlign: TextAlign.center, style: TextStyle(color: LXColors.muted, fontSize: 12))]),
                )
              else if (_gridView)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: app.myTracks.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: .78),
                  itemBuilder: (context, index) => _trackCard(context, app, app.myTracks[index], compact: true),
                )
              else
                ...app.myTracks.map((t) => Padding(padding: const EdgeInsets.only(bottom: 8), child: _trackCard(context, app, t))),
              const SizedBox(height: 16),
              const Text('Playlists', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              const SizedBox(height: 8),
              FutureBuilder<List<Map<String, Object?>>>(
                future: app.playlists(),
                builder: (c, ps) {
                  final pls = ps.data ?? [];
                  if (pls.isEmpty) {
                    return const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No playlists yet. Create one to save tracks you love.', style: TextStyle(color: LXColors.muted))));
                  }
                  return Column(
                    children: pls
                        .map((p) => Card(
                              child: ListTile(
                                leading: Container(width: 46, height: 46, decoration: BoxDecoration(color: LXColors.electricBlue.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.queue_music_rounded, color: LXColors.electricBlue)),
                                title: Text(p['name'] as String),
                                subtitle: const Text('Playlist'),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => _openPlaylist(context, app, widget.player, p['id'] as String, p['name'] as String),
                              ),
                            ))
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 24),
              const Center(child: Text('LX Music v0.1.0\nDeveloped and powered by LX Obsidian Labs.', textAlign: TextAlign.center, style: TextStyle(color: LXColors.muted, fontSize: 12))),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: LXColors.border)),
        child: Column(children: [Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)), const SizedBox(height: 4), Text(label, style: const TextStyle(color: LXColors.muted, fontSize: 12))]),
      ),
    );
  }
}

Future<void> _createPlaylist(BuildContext context, AppState app) async {
  final ctrl = TextEditingController();
  final name = await showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      backgroundColor: LXColors.surface,
      title: const Text('New playlist'),
      content: TextField(controller: ctrl, autofocus: true, decoration: const InputDecoration(hintText: 'Playlist name')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
        ElevatedButton(onPressed: () => Navigator.pop(c, ctrl.text.trim()), child: const Text('Create')),
      ],
    ),
  );
  if (name != null && name.isNotEmpty) {
    await app.createPlaylist(name);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Playlist "$name" created')));
  }
}

Future<void> _openPlaylist(BuildContext context, AppState app, PlayerService player, String id, String name) async {
  final tracks = await app.playlistTracks(id);
  if (!context.mounted) return;
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => Scaffold(
      appBar: AppBar(title: Text(name)),
      body: tracks.isEmpty
          ? const Center(child: Text('No tracks in this playlist yet.\nSave tracks from the feed.', textAlign: TextAlign.center, style: TextStyle(color: LXColors.muted)))
          : ListView.builder(
              itemCount: tracks.length,
              itemBuilder: (c, i) {
                final t = tracks[i];
                return ListTile(
                  leading: SizedBox(width: 50, height: 50, child: TrackArtwork(trackId: t.id, artworkPath: t.artworkPath, radius: 12, compact: true)),
                  title: Text(t.title),
                  subtitle: Text(t.artistName, style: const TextStyle(color: LXColors.muted)),
                  trailing: const Icon(Icons.play_arrow_rounded),
                  onTap: () {
                    player.playTrack(t, list: tracks, at: i);
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: player, child: PlayerScreen(track: t))));
                  },
                );
              },
            ),
    ),
  ));
}



