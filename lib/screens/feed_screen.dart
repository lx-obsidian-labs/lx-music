import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../services/player_service.dart';
import '../models/models.dart';
import '../theme.dart';
import 'comments_sheet.dart';
import 'player_screen.dart';

class FeedScreen extends StatefulWidget {
  final PlayerService player;
  const FeedScreen({super.key, required this.player});
  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<AppState>().refresh());
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final tracks = app.feed;
    return Scaffold(
      appBar: AppBar(
        title: const Text('LX Music', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Refresh feed',
            onPressed: () => app.refresh(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: tracks.isEmpty
          ? const _EmptyFeed()
          : PageView.builder(
              scrollDirection: Axis.vertical,
              itemCount: tracks.length,
              onPageChanged: (i) {
                final t = tracks[i];
                widget.player.playTrack(t, list: tracks, at: i);
                app.recordPlay(t);
              },
              itemBuilder: (context, i) {
                final t = tracks[i];
                return _FeedCard(track: t, player: widget.player, tracks: tracks, index: i);
              },
            ),
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.music_note_rounded, size: 72, color: LXColors.electricBlue),
            SizedBox(height: 16),
            Text('No music yet', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            SizedBox(height: 8),
            Text(
              'When creators upload owned music, it appears here in a vertical discovery feed. Be the first to share original sound from the Upload tab.',
              textAlign: TextAlign.center,
              style: TextStyle(color: LXColors.muted, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedCard extends StatelessWidget {
  final Track track;
  final PlayerService player;
  final List<Track> tracks;
  final int index;
  const _FeedCard({required this.track, required this.player, required this.tracks, required this.index});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [LXColors.obsidian2, LXColors.obsidian],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF3B82F6), Color(0x8B5CF6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: const [BoxShadow(color: Color(0x333B82F6), blurRadius: 40, offset: Offset(0, 20))],
                  ),
                  child: const Icon(Icons.album_rounded, size: 120, color: Colors.white70),
                ),
                const SizedBox(height: 24),
                Text(track.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
                const SizedBox(height: 6),
                Text(track.artistName, style: const TextStyle(color: LXColors.muted, fontSize: 16)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: LXColors.surface2, borderRadius: BorderRadius.circular(20), border: Border.all(color: LXColors.border)),
                  child: Text(track.genre?.isNotEmpty == true ? track.genre! : 'Original', style: const TextStyle(color: LXColors.muted, fontSize: 12)),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 16,
          bottom: 120,
          child: Column(
            children: [
              FutureBuilder<bool>(
                future: app.isLiked(track),
                builder: (c, s) {
                  final liked = s.data == true;
                  return _Action(icon: liked ? Icons.favorite : Icons.favorite_border, label: 'Like', color: liked ? LXColors.danger : Colors.white, onTap: () => app.toggleLike(track));
                },
              ),
              const SizedBox(height: 16),
              FutureBuilder<bool>(
                future: app.isFollowingArtist(track.artistProfileId),
                builder: (c, s) {
                  final f = s.data == true;
                  return _Action(icon: f ? Icons.person_remove : Icons.person_add_alt_1, label: f ? 'Following' : 'Follow', onTap: () => app.toggleFollowArtist(track.artistProfileId));
                },
              ),
              const SizedBox(height: 16),
              _Action(
                icon: Icons.mode_comment_outlined,
                label: 'Comment',
                onTap: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: LXColors.surface,
                  builder: (_) => ChangeNotifierProvider.value(value: app, child: CommentsSheet(track: track)),
                ),
              ),
              const SizedBox(height: 16),
              _Action(icon: Icons.playlist_add, label: 'Save', onTap: () => _addToPlaylist(context, app, track)),
            ],
          ),
        ),
        Positioned(
          left: 16,
          right: 90,
          bottom: 28,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [const Icon(Icons.verified, color: LXColors.electricBlue, size: 18), const SizedBox(width: 6), Flexible(child: Text(track.artistName, style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis))]),
              const SizedBox(height: 6),
              Text(track.description?.isNotEmpty == true ? track.description! : 'Original music on LX Music. Owned or licensed upload.', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: LXColors.muted)),
              const SizedBox(height: 10),
              Row(children: [
                IconButton(
                  tooltip: 'Play',
                  onPressed: () { player.playTrack(track, list: tracks, at: index); app.recordPlay(track); },
                  icon: const Icon(Icons.play_arrow_rounded, color: LXColors.electricBlue),
                ),
                IconButton(
                  tooltip: player.playing && player.current?.id == track.id ? 'Pause' : 'Play',
                  onPressed: () {
                    if (player.current?.id == track.id) {
                      player.toggle();
                    } else {
                      player.playTrack(track, list: tracks, at: index);
                      app.recordPlay(track);
                    }
                  },
                  icon: Icon(player.playing && player.current?.id == track.id ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: LXColors.electricBlue),
                ),
                IconButton(
                  tooltip: 'Open player',
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: player, child: PlayerScreen(track: track)))),
                  icon: const Icon(Icons.open_in_full_rounded, color: LXColors.electricBlue),
                ),
                const Spacer(),
                Text('${track.plays} plays', style: const TextStyle(color: LXColors.muted, fontSize: 12)),
              ]),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _addToPlaylist(BuildContext context, AppState app, Track track) async {
    final pls = await app.playlists();
    if (!context.mounted) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: LXColors.surface,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Save to playlist', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              const SizedBox(height: 8),
              if (pls.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('No playlists yet. Create one from your Profile.', style: TextStyle(color: LXColors.muted)),
                ),
              ...pls.map((p) => ListTile(
                  leading: const Icon(Icons.queue_music_rounded, color: LXColors.electricBlue),
                  title: Text(p['name'] as String),
                  onTap: () async {
                    await app.addToPlaylist(p['id'] as String, track.id);
                    if (c.mounted) Navigator.pop(c);
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added to ${p['name']}')));
                  },
                )),
            ],
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  const _Action({required this.icon, required this.label, required this.onTap, this.color = Colors.white});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(children: [Icon(icon, color: color, size: 30), const SizedBox(height: 4), Text(label, style: const TextStyle(fontSize: 11, color: LXColors.muted))]),
      ),
    );
  }
}