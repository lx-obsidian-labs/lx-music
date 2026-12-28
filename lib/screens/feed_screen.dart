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
        title: Row(children: [
          Container(width: 34, height: 34,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(11), gradient: const LinearGradient(colors: [LXColors.electricBlue, Color(0xFF172C59)])),
            child: const Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 20)),
          const SizedBox(width: 10),
          const Text('LX Music'),
        ]),
        actions: [IconButton(tooltip: 'Refresh feed', onPressed: app.loading ? null : () => app.refresh(), icon: const Icon(Icons.refresh_rounded))],
      ),
      body: app.loading && tracks.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : tracks.isEmpty
              ? const _EmptyFeed()
              : PageView.builder(
                  scrollDirection: Axis.vertical,
                  itemCount: tracks.length,
                  onPageChanged: (i) {
                    final t = tracks[i];
                    widget.player.playTrack(t, list: tracks, at: i);
                    app.recordPlay(t);
                  },
                  itemBuilder: (context, i) => _FeedCard(track: tracks[i], player: widget.player, tracks: tracks, index: i),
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
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 104, height: 104,
              decoration: BoxDecoration(shape: BoxShape.circle, color: LXColors.electricBlue.withValues(alpha: 0.10),
                border: Border.all(color: LXColors.electricBlue.withValues(alpha: 0.25))),
              child: const Icon(Icons.graphic_eq_rounded, size: 52, color: LXColors.electricBlue),
            ),
            const SizedBox(height: 22),
            const Text('Your next favourite starts here.', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, letterSpacing: -0.6), textAlign: TextAlign.center),
            const SizedBox(height: 9),
            const Text('The feed is ready for independent sound. When creators publish owned or licensed music, their tracks will appear here.',
              textAlign: TextAlign.center, style: TextStyle(color: LXColors.muted, height: 1.5)),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
              decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(30), border: Border.all(color: LXColors.border)),
              child: const Text('INDEPENDENT MUSIC · CREATOR FIRST', style: TextStyle(color: LXColors.muted, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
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
    final isCurrent = player.current?.id == track.id;
    final isPlaying = isCurrent && player.playing;
    final genre = track.genre?.isNotEmpty == true ? track.genre! : 'Original sound';

    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF171E31), Color(0xFF0B0D14), Color(0xFF111A2B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        )),
        Positioned(top: -100, right: -100, child: Container(
          width: 300, height: 300,
          decoration: BoxDecoration(shape: BoxShape.circle,
            gradient: RadialGradient(colors: [LXColors.electricBlue.withValues(alpha: 0.18), Colors.transparent])),
        )),
        Center(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 20, 28, 150),
            child: GestureDetector(
              onTap: () {
                if (isCurrent) { player.toggle(); }
                else { player.playTrack(track, list: tracks, at: index); app.recordPlay(track); }
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 238, height: 238, padding: const EdgeInsets.all(1.5),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(30),
                      gradient: const LinearGradient(colors: [LXColors.electricBlue, Color(0xFF263B67), Color(0xFF10131D)]),
                      boxShadow: [BoxShadow(color: LXColors.electricBlue.withValues(alpha: 0.17), blurRadius: 55, offset: const Offset(0, 24))]),
                    child: Container(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(29),
                        gradient: const LinearGradient(colors: [Color(0xFF202B45), Color(0xFF111520)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
                      child: Stack(alignment: Alignment.center, children: [
                        Positioned(top: 20, right: 22, child: Icon(Icons.graphic_eq_rounded, size: 35, color: Colors.white.withValues(alpha: 0.12))),
                        Column(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.album_rounded, size: 88, color: Color(0xFFB9C9EF)),
                          const SizedBox(height: 14),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 22),
                            child: Text(track.title.trim().isEmpty ? 'LX MUSIC' : track.title.trim().toUpperCase(),
                              maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 1.2, color: Colors.white)),
                          ),
                        ]),
                        if (isPlaying) Positioned(bottom: 13, child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.38), borderRadius: BorderRadius.circular(20)),
                          child: const Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.equalizer_rounded, color: LXColors.electricBlue, size: 14), SizedBox(width: 5),
                            Text('NOW PLAYING', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
                          ]),
                        )),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(track.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: -0.8), textAlign: TextAlign.center),
                  const SizedBox(height: 7),
                  Text(track.artistName, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFFB5BED1), fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.09))),
                    child: Text(genre, style: const TextStyle(color: Color(0xFFB5BED1), fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(right: 13, bottom: 112, child: Column(children: [
          FutureBuilder<bool>(
            future: app.isLiked(track),
            builder: (c, s) {
              final liked = s.data == true;
              return _Action(icon: liked ? Icons.favorite_rounded : Icons.favorite_border_rounded, label: 'Like',
                color: liked ? LXColors.danger : Colors.white, onTap: () => app.toggleLike(track));
            },
          ),
          const SizedBox(height: 18),
          FutureBuilder<bool>(
            future: app.isFollowingArtist(track.artistProfileId),
            builder: (c, s) {
              final following = s.data == true;
              return _Action(icon: following ? Icons.person_remove_alt_1_rounded : Icons.person_add_alt_1_rounded,
                label: following ? 'Following' : 'Follow', onTap: () => app.toggleFollowArtist(track.artistProfileId));
            },
          ),
          const SizedBox(height: 18),
          _Action(icon: Icons.mode_comment_outlined, label: 'Comment', onTap: () => showModalBottomSheet(
            context: context, isScrollControlled: true, backgroundColor: LXColors.surface,
            builder: (_) => ChangeNotifierProvider.value(value: app, child: CommentsSheet(track: track)),
          )),
          const SizedBox(height: 18),
          _Action(icon: Icons.playlist_add_rounded, label: 'Save', onTap: () => _addToPlaylist(context, app, track)),
        ])),
        Positioned(left: 17, right: 82, bottom: 18, child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.music_note_rounded, color: LXColors.electricBlue, size: 17), const SizedBox(width: 5),
              Flexible(child: Text(track.artistName, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13))),
            ]),
            const SizedBox(height: 5),
            Text(track.description?.isNotEmpty == true ? track.description! : 'Discover independent music on LX Music.',
              maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: LXColors.muted, fontSize: 12, height: 1.35)),
            const SizedBox(height: 7),
            Row(children: [
              IconButton(
                tooltip: isPlaying ? 'Pause' : 'Play', visualDensity: VisualDensity.compact,
                onPressed: () {
                  if (isCurrent) { player.toggle(); }
                  else { player.playTrack(track, list: tracks, at: index); app.recordPlay(track); }
                },
                icon: Icon(isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: LXColors.electricBlue, size: 30),
              ),
              const SizedBox(width: 3),
              Text('${track.plays} plays', style: const TextStyle(color: LXColors.muted, fontSize: 11, fontWeight: FontWeight.w600)),
              const Spacer(),
              IconButton(
                tooltip: 'Open player', visualDensity: VisualDensity.compact,
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider.value(value: player, child: PlayerScreen(track: track)))),
                icon: const Icon(Icons.open_in_full_rounded, color: LXColors.muted, size: 19),
              ),
            ]),
          ],
        )),
      ],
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
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 52,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(children: [
            Container(width: 43, height: 43,
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.25), shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.10))),
              child: Icon(icon, color: color, size: 22)),
            const SizedBox(height: 5),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 9, color: Colors.white70, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }
}

Future<void> _addToPlaylist(BuildContext context, AppState app, Track track) async {
  final playlists = await app.playlists();
  if (!context.mounted) return;
  showModalBottomSheet(
    context: context, backgroundColor: LXColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Save to playlist', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
          Text('Add “${track.title}” to one of your collections.', style: const TextStyle(color: LXColors.muted, fontSize: 12)),
          const SizedBox(height: 12),
          if (playlists.isEmpty) const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Text('No playlists yet. Create one from your Profile.', style: TextStyle(color: LXColors.muted)),
          ),
          ...playlists.map((p) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(width: 42, height: 42,
              decoration: BoxDecoration(color: LXColors.electricBlue.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.queue_music_rounded, color: LXColors.electricBlue)),
            title: Text(p['name'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.add_rounded, color: LXColors.muted),
            onTap: () async {
              await app.addToPlaylist(p['id'] as String, track.id);
              if (c.mounted) Navigator.pop(c);
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added to ${p['name']}')));
            },
          )),
        ]),
      ),
    ),
  );
}
