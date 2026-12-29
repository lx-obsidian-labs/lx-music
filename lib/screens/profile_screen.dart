import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../services/player_service.dart';
import '../theme.dart';
import '../models/models.dart';
import 'player_screen.dart';
import 'auth_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  final PlayerService player;
  const ProfileScreen({super.key, required this.player});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, int> _stats = const {'followers': 0, 'following': 0};
  List<Map<String, Object?>> _playlists = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final app = context.read<AppState>();
    try {
      final results = await Future.wait([app.myStats(), app.playlists()]);
      if (!mounted) return;
      setState(() {
        _stats = results[0] as Map<String, int>;
        _playlists = results[1] as List<Map<String, Object?>>;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Could not load your profile stats. Pull to retry.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createPlaylist() async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: LXColors.surface2,
        title: const Text('New playlist', style: TextStyle(color: LXColors.text)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 60,
          decoration: const InputDecoration(hintText: 'Playlist name'),
          onSubmitted: (v) => Navigator.pop(c, v.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, ctrl.text.trim()), child: const Text('Create')),
        ],
      ),
    );
    if (!mounted || name == null || name.isEmpty) return;
    final created = await context.read<AppState>().createPlaylist(name);
    if (!mounted) return;
    if (created == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.read<AppState>().error ?? 'Could not create playlist.')),
      );
      return;
    }
    await _load();
  }

  Future<void> _deletePlaylist(String id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: LXColors.surface2,
        title: const Text('Delete playlist?', style: TextStyle(color: LXColors.text)),
        content: Text('Delete "$name"? Your uploaded files will not be removed.',
            style: const TextStyle(color: LXColors.muted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (!mounted || confirm != true) return;
    await context.read<AppState>().deletePlaylist(id);
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final u = app.currentUser;
    if (u == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Sign in to see your profile.', style: TextStyle(color: LXColors.muted)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                  (_) => false,
                ),
                child: const Text('Sign in'),
              ),
            ],
          ),
        ),
      );
    }
    final myTracks = app.myTracks;
    return Scaffold(
      body: SafeArea(
          child: RefreshIndicator(
          onRefresh: () async { await app.refresh(); await _load(); },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _ProfileHero(
                displayName: u.displayName,
                username: u.username,
                isArtist: u.isArtist,
                onEdit: () => _showEditDialog(u.displayName),
                onSignOut: () => _confirmSignOut(app),
                onSettings: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
              ),
              const SizedBox(height: 20),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(_error!, style: const TextStyle(color: LXColors.danger, fontSize: 12)),
                ),
              Row(
                children: [
                  Expanded(child: _StatCard(label: 'Uploads', value: '${myTracks.length}', icon: Icons.library_music_outlined)),
                  const SizedBox(width: 10),
                  Expanded(child: _StatCard(label: 'Followers', value: _loading ? '…' : '${_stats['followers'] ?? 0}', icon: Icons.people_outline)),
                  const SizedBox(width: 10),
                  Expanded(child: _StatCard(label: 'Following', value: _loading ? '…' : '${_stats['following'] ?? 0}', icon: Icons.person_add_alt_1_outlined)),
                ],
              ),
              const SizedBox(height: 24),
              _SectionTitle('Your uploads'),
              const SizedBox(height: 8),
              if (myTracks.isEmpty)
                _EmptyState(
                  icon: Icons.upload_outlined,
                  title: 'No uploads yet',
                  subtitle: 'Use Upload to publish owned music. Each upload is scanned and tagged to your artist profile.',
                )
              else
                ...myTracks.map((t) => _TrackCard(track: t, player: widget.player)),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Expanded(child: _SectionTitle('Playlists')),
                  IconButton(
                    tooltip: 'New playlist',
                    onPressed: _createPlaylist,
                    icon: const Icon(Icons.add_circle_outline, color: LXColors.electricBlue),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_playlists.isEmpty)
                _EmptyState(
                  icon: Icons.queue_music_outlined,
                  title: _loading ? 'Loading playlists...' : 'No playlists yet',
                  subtitle: 'Create one here or save tracks from the feed to build your collection.',
                )
              else
                ..._playlists.map((p) {
                  final id = (p['id'] ?? '').toString();
                  final name = (p['name'] ?? 'Playlist').toString();
                  return Card(
                    child: ListTile(
                      leading: Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), gradient: const LinearGradient(colors: [LXColors.electricBlue, LXColors.electricIndigo])),
                        child: const Icon(Icons.queue_music, color: Colors.white),
                      ),
                      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700, color: LXColors.text)),
                      subtitle: const Text('Tap to open', style: TextStyle(color: LXColors.muted)),
                      trailing: IconButton(
                        tooltip: 'Delete playlist',
                        onPressed: () => _deletePlaylist(id, name),
                        icon: const Icon(Icons.delete_outline, color: LXColors.muted),
                      ),
                      onTap: () => _openPlaylist(context, app, widget.player, id, name),
                    ),
                  );
                }),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: LXColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: LXColors.border),
                ),
                child: const Column(
                  children: [
                    Text('LX Music by LX Obsidian Labs', style: TextStyle(fontWeight: FontWeight.w700)),
                    SizedBox(height: 6),
                    Text(
                      'Upload only music you own or are licensed to distribute. Scans reduce risk but do not prove ownership.',
                      style: TextStyle(color: LXColors.muted, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('Developed and powered by LX Obsidian Labs.', style: TextStyle(color: LXColors.muted, fontSize: 12), textAlign: TextAlign.center),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(AppState app) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: LXColors.surface2,
        title: const Text('Sign out?', style: TextStyle(color: LXColors.text)),
        content: const Text('You can sign back in anytime. Your uploads and playlists stay saved on this device.', style: TextStyle(color: LXColors.muted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sign out')),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await app.logout();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const AuthScreen()), (_) => false);
    }
  }

  Future<void> _showEditDialog(String currentName) async {
    final ctrl = TextEditingController(text: currentName);
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: LXColors.surface2,
        title: const Text('Edit display name', style: TextStyle(color: LXColors.text)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 60,
          decoration: const InputDecoration(hintText: 'Display name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, ctrl.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (!mounted || name == null || name.isEmpty) return;
    await context.read<AppState>().updateProfile(displayName: name);
  }

  void _openPlaylist(BuildContext context, AppState app, PlayerService player, String id, String name) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _PlaylistScreen(playlistId: id, name: name, player: player),
    ));
  }
}

class _PlaylistScreen extends StatefulWidget {
  final String playlistId;
  final String name;
  final PlayerService player;
  const _PlaylistScreen({required this.playlistId, required this.name, required this.player});

  @override
  State<_PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<_PlaylistScreen> {
  List<Track> _tracks = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final tracks = await context.read<AppState>().playlistTracks(widget.playlistId);
    if (!mounted) return;
    setState(() {
      _tracks = tracks;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _tracks.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No tracks in this playlist yet.\nSave tracks from the feed.', textAlign: TextAlign.center, style: TextStyle(color: LXColors.muted)),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    itemCount: _tracks.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, color: LXColors.border),
                    itemBuilder: (c, i) {
                      final t = _tracks[i];
                      return ListTile(
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            gradient: const LinearGradient(colors: [LXColors.electricBlue, LXColors.electricIndigo]),
                          ),
                          child: const Icon(Icons.music_note, color: Colors.white),
                        ),
                        title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w700, color: LXColors.text)),
                        subtitle: Text(t.artistName, style: const TextStyle(color: LXColors.muted)),
                        trailing: IconButton(
                          tooltip: 'Remove from playlist',
                          onPressed: () async {
                            await app.removeFromPlaylist(widget.playlistId, t.id);
                            if (mounted) await _load();
                          },
                          icon: const Icon(Icons.remove_circle_outline, color: LXColors.muted),
                        ),
                        onTap: () {
                          app.recordPlay(t);
                          widget.player.playTrack(t, list: _tracks, at: i);
                          Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: widget.player, child: PlayerScreen(track: t))));
                        },
                      );
                    },
                  ),
                ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  final String? displayName;
  final String username;
  final bool isArtist;
  final VoidCallback onEdit;
  final VoidCallback onSignOut;
  final VoidCallback onSettings;
  const _ProfileHero({required this.displayName, required this.username, required this.isArtist, required this.onEdit, required this.onSignOut, required this.onSettings});

  @override
  Widget build(BuildContext context) {
    final name = (displayName == null || displayName!.trim().isEmpty) ? username : displayName!;
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'L';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(colors: [Color(0xFF1E3A8A), Color(0xFF7C3AED), Color(0xFF3B82F6)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        boxShadow: [BoxShadow(color: const Color(0x663B82F6), blurRadius: 24, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 38,
                backgroundColor: Colors.white.withValues(alpha: 0.18),
                child: Text(initial, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text('@$username', style: const TextStyle(color: Color(0xFFDDE7FF), fontSize: 13)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(999)),
                    child: Text(isArtist ? 'Artist account' : 'Listener account', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: onEdit,
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white38)),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit name'),
              ),
              OutlinedButton.icon(
                onPressed: onSettings,
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white38)),
                icon: const Icon(Icons.settings_outlined, size: 18),
                label: const Text('Settings'),
              ),
              Tooltip(
                message: 'Sign out',
                child: OutlinedButton(
                  onPressed: onSignOut,
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white38)),
                  child: const Icon(Icons.logout, size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatCard({required this.label, required this.value, required this.icon});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: LXColors.border)),
      child: Column(children: [
        Icon(icon, color: LXColors.electricBlue, size: 20),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: LXColors.muted, fontSize: 11)),
      ]),
    );
  }
}

class _TrackCard extends StatelessWidget {
  final Track track;
  final PlayerService player;
  const _TrackCard({required this.track, required this.player});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Container(width: 46, height: 46, decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), gradient: const LinearGradient(colors: [LXColors.electricBlue, LXColors.electricIndigo])), child: const Icon(Icons.music_note, color: Colors.white)),
        title: Text(track.title, style: const TextStyle(fontWeight: FontWeight.w700, color: LXColors.text)),
        subtitle: Text('${track.genre?.isNotEmpty == true ? track.genre : 'Original'} · ${track.plays} plays', style: const TextStyle(color: LXColors.muted)),
        trailing: const Icon(Icons.play_circle_fill, color: LXColors.electricBlue),
        onTap: () {
          context.read<AppState>().recordPlay(track);
          player.playTrack(track, list: [track], at: 0);
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: player, child: PlayerScreen(track: track))));
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: LXColors.text));
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _EmptyState({required this.icon, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: LXColors.border)),
      child: Column(children: [
        Icon(icon, color: LXColors.muted, size: 30),
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: LXColors.text)),
        const SizedBox(height: 6),
        Text(subtitle, style: const TextStyle(color: LXColors.muted, fontSize: 12), textAlign: TextAlign.center),
      ]),
    );
  }
}
