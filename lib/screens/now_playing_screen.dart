import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/player_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../screens/comments_sheet.dart';

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key, required this.track});

  final Track track;
  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  final player = AudioService.instance.player;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _liked = false;
  String? _lyrics;

  @override
  void initState() {
    super.initState();
    _liked = context.read<AppState>().isLiked(widget.track.id);
    _position = player.position;
    _duration = player.duration ?? Duration.zero;
    player.positionStream.listen((p) {
      if (!mounted) return;
      setState(() => _position = p);
    });
    player.durationStream.listen((d) {
      if (!mounted) return;
      setState(() => _duration = d ?? Duration.zero);
    });
    _fetchLyrics();
  }

  Future<void> _fetchLyrics() async {
    // TODO: Implement lyrics fetching from lyrics service
    if (!mounted) return;
    setState(() => _lyrics = 'Lyrics unavailable. Connect to a lyrics service for full text.');
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final t = context.watch<PlayerService>().current ?? widget.track;
    final app = context.read<AppState>();
    final isPlaying = player.playing;

    return Scaffold(
      backgroundColor: isDark ? LXColors.obsidian : LXColors.surfaceLight,
      appBar: _buildAppBar(context, isDark, colorScheme),
      body: _buildBody(context, isDark, colorScheme, t, app, isPlaying),
    );
  }

  AppBar _buildAppBar(BuildContext context, bool isDark, ColorScheme colorScheme) {
    return AppBar(
      backgroundColor: Colors.transparent,
      foregroundColor: isDark ? LXColors.text : LXColors.obsidianLight,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, size: 20),
        onPressed: () => Navigator.pop(context),
        tooltip: 'Back',
      ),
      title: const Text('Now Playing', style: TextStyle(fontWeight: FontWeight.w800)),
      actions: [
        IconButton(
          icon: const Icon(Icons.more_vert),
          tooltip: 'Menu',
          onPressed: () => _showMenu(),
        ),
      ],
    );
  }

  Widget _buildBody(
      BuildContext context, bool isDark, ColorScheme colorScheme, Track t,
      AppState app, bool isPlaying) {
    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        // Section 1: Top bar with collapse
        _buildTopBar(isDark),

        // Section 2: Artwork
        _buildArtworkSection(t, isDark, colorScheme),

        // Section 3: Track info with like button
        _buildTrackInfoSection(t, isDark, colorScheme, app),

        // Section 4: Scrubber
        _buildScrubberSection(isDark, colorScheme),

        // Section 5: Main controls (play/pause is largest)
        _buildMainControlsSection(isDark, colorScheme, isPlaying),

        // Section 6: Secondary row (output, share, queue)
        _buildSecondaryRowSection(isDark, colorScheme),

        // Section 7: Below the fold (lyrics, credits)
        _buildBelowFoldSection(isDark, colorScheme, t, app),
      ],
    );
  }

  Widget _buildTopBar(bool isDark) {
    return SliverToBoxAdapter(
      child: Container(
        color: isDark ? LXColors.surface : LXColors.surfaceLight,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 20),
              onPressed: () => Navigator.pop(context),
              tooltip: 'Back',
            ),
            const Expanded(child: Text('Now Playing')),
            IconButton(
              icon: const Icon(Icons.more_vert),
              tooltip: 'Menu',
              onPressed: () => _showMenu(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArtworkSection(Track t, bool isDark, ColorScheme colorScheme) {
    return SliverToBoxAdapter(
      child: Container(
        color: isDark ? LXColors.surface : LXColors.surfaceLight,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(bottom: Radius.radiusCurve(20)),
          child: t.artworkPath.isNotEmpty
              ? Image.network(
                  t.artworkPath,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  color: colorScheme.secondaryContainer.withOpacity(0.3),
                  colorBlendMode: BlendMode.multiply,
                  errorBuilder: (_, __, ___) => _buildArtworkFallback(colorScheme),
                )
              : _buildArtworkFallback(colorScheme),
        ),
      ),
    );
  }

  Widget _buildArtworkFallback(ColorScheme colorScheme) {
    return Container(
      height: 200,
      color: colorScheme.surfaceVariant,
      child: const Center(
        child: Icon(Icons.music_note, size: 80, color: Colors.white54),
      ),
    );
  }

  Widget _buildTrackInfoSection(Track t, bool isDark, ColorScheme colorScheme, AppState app) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 8),
            Text(
              t.title,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: isDark ? LXColors.text : LXColors.obsidianLight,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              t.artistName,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? LXColors.muted : LXColors.mutedLight,
              ),
            ),
            const SizedBox(height: 8),
            // Like button
            IconButton(
              icon: Icon(
                _liked ? Icons.favorite : Icons.favorite_border,
                color: _liked ? LXColors.danger : LXColors.muted,
                size: 28,
              ),
              onPressed: () => setState(() => _liked = !_liked),
              tooltip: _liked ? 'Unlike' : 'Like',
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildScrubberSection(bool isDark, ColorScheme colorScheme) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            Slider(
              value: _position.inMilliseconds /
                  (_duration.inMilliseconds > 0 ? _duration.inMilliseconds : 1)
                      .clamp(0.0, 1.0),
              activeColor: LXColors.electricBlue,
              inactiveColor: isDark ? LXColors.surface3 : LXColors.surfaceLight,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDuration(_position),
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  Text(
                    _formatDuration(_duration),
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainControlsSection(
      bool isDark, ColorScheme colorScheme, bool isPlaying) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              iconSize: 34,
              tooltip: 'Previous',
              onPressed: () => player.prev,
              icon: const Icon(Icons.skip_previous_rounded),
            ),
            const SizedBox(width: 16),
            // LARGEST - play/pause button
            Container(
              decoration: BoxDecoration(
                color: LXColors.primaryButton,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                iconSize: 38,
                tooltip: isPlaying ? 'Pause' : 'Play',
                onPressed: player.toggle,
                icon: Icon(
                  isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 16),
            IconButton(
              iconSize: 34,
              tooltip: 'Next',
              onPressed: player.next,
              icon: const Icon(Icons.skip_next_rounded),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryRowSection(bool isDark, ColorScheme colorScheme) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.volume_up, size: 20),
              onPressed: () => _showOutputDevices(),
              tooltip: 'Output device',
            ),
            const SizedBox(width: 16),
            IconButton(
              icon: const Icon(Icons.share, size: 20),
              onPressed: () => _shareTrack(),
              tooltip: 'Share',
            ),
            const SizedBox(width: 16),
            IconButton(
              icon: const Icon(Icons.queue, size: 20),
              onPressed: () => _showQueue(),
              tooltip: 'Queue',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBelowFoldSection(bool isDark, ColorScheme colorScheme, Track t, AppState app) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_lyrics != null) ...[
              const Text(
                'Lyrics',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200),
                child: SingleChildScrollView(
                  child: Text(
                    _lyrics!,
                    style: const TextStyle(color: Colors.white70, height: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
            const Text(
              'Credits',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text('Artist: ${t.artistName}',
                style: const TextStyle(color: Colors.white54, fontSize: 14)),
            const SizedBox(height: 4),
            Text('Album: ${t.genre ?? 'Original'}',
                style: const TextStyle(color: Colors.white54, fontSize: 14)),
            const SizedBox(height: 24),
            const Text(
              'Developed and powered by LX Obsidian Labs.',
              style: TextStyle(color: Colors.white54, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showMenu() {
    // TODO: Implement menu shown in top bar
  }

  void _shareTrack() {
    // TODO: Implement share functionality
  }

  void _showOutputDevices() {
    // TODO: Implement output device picker (AirPlay, Cast, Bluetooth)
  }

  void _showQueue() {
    // TODO: Implement queue view
  }

  static String _fmt(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }
}