import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../services/player_service.dart';
import '../theme.dart';
import 'player_screen.dart';
import 'auth_screen.dart';
import '../widgets/track_artwork.dart';

class ProfileScreen extends StatelessWidget {
  final PlayerService player;
  const ProfileScreen({super.key, required this.player});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final u = app.currentUser;
    if (u == null) return const SizedBox.shrink();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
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
              OutlinedButton.icon(onPressed: () => _createPlaylist(context, app), icon: const Icon(Icons.playlist_add), label: const Text('New playlist')),
              const SizedBox(height: 20),
              const Text('Your uploads', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              const SizedBox(height: 8),
              if (app.myTracks.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No uploads yet. Use Upload to publish owned music. Each upload is scanned and tagged to your artist profile.', style: TextStyle(color: LXColors.muted)),
                  ),
                )
              else
                ...app.myTracks.map((t) => Card(
                      child: ListTile(
                        leading: SizedBox(width: 54, height: 54, child: TrackArtwork(trackId: t.id, artworkPath: t.artworkPath, radius: 12, compact: true)),
                        title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('${t.artistName} · ${t.status} · fp ${t.fingerprint.length > 10 ? t.fingerprint.substring(0, 10) : t.fingerprint}…', style: const TextStyle(color: LXColors.muted)),
                        trailing: IconButton(
                          tooltip: 'Play',
                          icon: const Icon(Icons.play_arrow_rounded),
                          onPressed: () {
                            player.playTrack(t, list: app.myTracks, at: app.myTracks.indexOf(t));
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: player, child: PlayerScreen(track: t))));
                          },
                        ),
                      ),
                    )),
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
                                onTap: () => _openPlaylist(context, app, player, p['id'] as String, p['name'] as String),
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



