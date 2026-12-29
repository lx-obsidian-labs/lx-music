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
  final VoidCallback? onUploadTap;
  const FeedScreen({super.key, required this.player, this.onUploadTap});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  String? _playedId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoPlayInitial());
  }

  void _autoPlayInitial() {
    final app = context.read<AppState>();
    final tracks = app.feed;
    if (tracks.isEmpty || widget.player.current != null) return;
    _playAt(tracks, 0, app);
  }

  void _playAt(List<Track> tracks, int i, AppState app) {
    final t = tracks[i];
    widget.player.playTrack(t, list: tracks, at: i);
    if (_playedId != t.id) {
      _playedId = t.id;
      app.recordPlay(t);
    }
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
      body: app.loading && tracks.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : tracks.isEmpty
              ? _EmptyFeed(onUploadTap: widget.onUploadTap)
              : PageView.builder(
                  scrollDirection: Axis.vertical,
                  itemCount: tracks.length,
                  onPageChanged: (i) => _playAt(tracks, i, app),
                  itemBuilder: (context, i) => _FeedCard(
                    key: ValueKey(tracks[i].id),
                    track: tracks[i],
                    player: widget.player,
                    tracks: tracks,
                    index: i,
                    onPlay: () => _playAt(tracks, i, app),
                  ),
                ),
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  final VoidCallback? onUploadTap;
  const _EmptyFeed({this.onUploadTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.music_note_rounded, size: 72, color: LXColors.electricBlue),
            const SizedBox(height: 16),
            const Text('No music yet', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: LXColors.text)),
            const SizedBox(height: 8),
            const Text(
              'When creators upload owned music, it appears here in a vertical discovery feed. Be the first to share original sound.',
              textAlign: TextAlign.center,
              style: TextStyle(color: LXColors.muted, height: 1.4),
            ),
            if (onUploadTap != null) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onUploadTap,
                icon: const Icon(Icons.upload_rounded),
                label: const Text('Upload first track'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FeedCard extends StatefulWidget {
  final Track track;
  final PlayerService player;
  final List<Track> tracks;
  final int index;
  final VoidCallback onPlay;
  const _FeedCard({
    super.key,
    required this.track,
    required this.player,
    required this.tracks,
    required this.index,
    required this.onPlay,
  });

  @override
  State<_FeedCard> createState() => _FeedCardState();
}

class _FeedCardState extends State<_FeedCard> {
  Future<bool>? _liked;
  Future<bool>? _following;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = context.read<AppState>();
    _liked ??= app.isLiked(widget.track);
    _following ??= app.isFollowingArtist(widget.track.artistProfileId);
  }

  Future<void> _toggleLike(AppState app) async {
    await app.toggleLike(widget.track);
    if (!mounted) return;
    setState(() => _liked = app.isLiked(widget.track));
  }

  Future<void> _toggleFollow(AppState app) async {
    await app.toggleFollowArtist(widget.track.artistProfileId);
    if (!mounted) return;
    setState(() => _following = app.isFollowingArtist(widget.track.artistProfileId));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final t = widget.track;
    final player = widget.player;
    final isCurrent = player.current?.id == t.id;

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
          child: LayoutBuilder(
            builder: (context, constraints) => Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 220,
                    height: 220,
                    constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.38),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: const LinearGradient(
                        colors: [LXColors.electricBlue, LXColors.electricIndigo],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: LXColors.electricBlue.withValues(alpha: 0.28),
                          blurRadius: 36,
                          offset: const Offset(0, 18),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.album_rounded, size: 110, color: Colors.white70),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    t.title,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: LXColors.text),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(t.artistName, style: const TextStyle(color: LXColors.muted, fontSize: 16)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: LXColors.surface2,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: LXColors.border),
                    ),
                    child: Text(
                      t.genre?.isNotEmpty == true ? t.genre! : 'Original',
                      style: const TextStyle(color: LXColors.muted, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          right: 10,
          bottom: 110,
          child: Column(
            children: [
              FutureBuilder<bool>(
                future: _liked,
                builder: (c, s) {
                  final liked = s.data == true;
                  return _Action(
                    icon: liked ? Icons.favorite : Icons.favorite_border,
                    label: 'Like',
                    color: liked ? LXColors.danger : Colors.white,
                    onTap: () => _toggleLike(app),
                  );
                },
              ),
              const SizedBox(height: 12),
              FutureBuilder<bool>(
                future: _following,
                builder: (c, s) {
                  final f = s.data == true;
                  return _Action(
                    icon: f ? Icons.person_remove : Icons.person_add_alt_1,
                    label: f ? 'Following' : 'Follow',
                    onTap: () => _toggleFollow(app),
                  );
                },
              ),
              const SizedBox(height: 12),
              _Action(
                icon: Icons.mode_comment_outlined,
                label: 'Comment',
                onTap: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: LXColors.surface,
                  builder: (_) => ChangeNotifierProvider.value(value: app, child: CommentsSheet(track: t)),
                ),
              ),
              const SizedBox(height: 12),
              _Action(icon: Icons.playlist_add, label: 'Save', onTap: () => _addToPlaylist(context, app, t)),
            ],
          ),
        ),
        Positioned(
          left: 16,
          right: 84,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '@${t.artistName}',
                style: const TextStyle(fontWeight: FontWeight.w700, color: LXColors.text),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                t.description?.isNotEmpty == true ? t.description! : 'Original music on LX Music.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: LXColors.muted),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    tooltip: isCurrent && player.playing ? 'Pause' : 'Play',
                    onPressed: () {
                      if (isCurrent) {
                        player.toggle();
                      } else {
                        widget.onPlay();
                      }
                    },
                    icon: Icon(
                      isCurrent && player.playing ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                      color: LXColors.electricBlue,
                      size: 36,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Open player',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider.value(value: player, child: PlayerScreen(track: t)),
                      ),
                    ),
                    icon: const Icon(Icons.open_in_full_rounded, color: LXColors.muted),
                  ),
                  const Spacer(),
                  Text('${t.plays} plays', style: const TextStyle(color: LXColors.muted, fontSize: 12)),
                ],
              ),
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
              const Text('Save to playlist', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: LXColors.text)),
              const SizedBox(height: 8),
              if (pls.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Text('Create a playlist to start saving tracks.', style: TextStyle(color: LXColors.muted)),
                ),
              ...pls.map((p) => ListTile(
                  leading: const Icon(Icons.queue_music_rounded, color: LXColors.electricBlue),
                  title: Text(p['name'] as String),
                  onTap: () async {
                    await app.addToPlaylist(p['id'] as String, track.id);
                    if (c.mounted) Navigator.pop(c);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added to ${p['name']}')));
                    }
                  },
                )),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final name = await _showCreatePlaylistDialog(c);
                    if (name == null) return;
                    final id = await app.createPlaylist(name);
                    if (id != null) await app.addToPlaylist(id, track.id);
                    if (c.mounted) Navigator.pop(c);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(id != null ? 'Playlist created and track saved' : 'Could not create playlist')),
                      );
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Create new playlist'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Future<String?> _showCreatePlaylistDialog(BuildContext context) async {
    final controller = TextEditingController();
    try {
      return await showDialog<String>(
        context: context,
        builder: (c) => AlertDialog(
          backgroundColor: LXColors.surface2,
          title: const Text('New playlist', style: TextStyle(color: LXColors.text)),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Playlist name'),
            textInputAction: TextInputAction.done,
            onSubmitted: (v) => Navigator.pop(c, v.trim().isEmpty ? null : v.trim()),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(
              onPressed: () => Navigator.pop(c, controller.text.trim().isEmpty ? null : controller.text.trim()),
              child: const Text('Create'),
            ),
          ],
        ),
      );
    } finally {
      controller.dispose();
    }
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
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 11, color: LXColors.muted)),
          ],
        ),
      ),
    );
  }
}
