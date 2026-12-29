import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../services/player_service.dart';
import '../models/models.dart';
import '../theme.dart';
import 'player_screen.dart';

class LibraryScreen extends StatefulWidget {
  final PlayerService player;
  const LibraryScreen({super.key, required this.player});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  List<Track> _tracks = [];
  bool _loading = true;
  String? _msg;
  bool _showDeviceScan = false;
  List<dynamic> _deviceSongs = [];
  bool _deviceHasPermission = false;

  @override
  void initState() {
    super.initState();
    _loadUploadedTracks();
  }

  Future<void> _loadUploadedTracks() async {
    final app = context.read<AppState>();
    if (app.currentUser == null) {
      setState(() {
        _tracks = [];
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    try {
      final tracks = await app.myTracks();
      if (!mounted) return;
      setState(() {
        _tracks = tracks;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _msg = 'Could not load your library. Pull to retry.';
      });
    }
  }

  Future<void> _scanDeviceAudio() async {
    // TODO: Implement device audio scan similar to original library_screen
    // For now, just mark that we attempted it
    if (!mounted) return;
    setState(() => _showDeviceScan = true);
    // TODO: Request permissions, scan with OnAudioQuery, add to _deviceSongs
    // For now just hide after short delay
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() => _showDeviceScan = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final app = context.read<AppState>();
    final hasTracks = _tracks.isNotEmpty || _deviceHasPermission || _deviceSongs.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        actions: [
          IconButton(
            tooltip: 'Scan device audio',
            onPressed: () => _scanDeviceAudio(),
            icon: const Icon(Icons.download_outlined),
          ),
        ],
      ),
      body: _buildBody(context, isDark, colorScheme, app, hasTracks),
    );
  }

  Widget _buildBody(
      BuildContext context, bool isDark, ColorScheme colorScheme, AppState app, bool hasTracks) {
    // Section 1: Your uploaded tracks
    final uploadedSection = _buildUploadedSection(app, isDark);

    // Section 2: Device audio scan (optional)
    final deviceSection = _buildDeviceSection(isDark);

    // Section 3: Empty states
    final emptySection = _buildEmptySection(isDark);

    if (!_showDeviceScan && _tracks.isEmpty && !_deviceHasPermission) {
      return CustomScrollView(
        slivers: [
          // Uploaded tracks header
          _buildHeader('Your Uploads'),
          // Empty state if no tracks at all
          emptySection,
        ],
      );
    }

    if (_showDeviceScan) {
      return CustomScrollView(
        slivers: [
          _buildHeader('Scan Device Audio'),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          ),
        ],
      );
    }

    return CustomScrollView(
      slivers: [
        // Header with add button
        _buildHeaderWithAdd(_tracks.length),
        // Tracks list
        _buildTracksList(_tracks, isDark, colorScheme),
      ],
    );
  }

  Widget _buildHeader(String title) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: isDark ? LXColors.text : LXColors.obsidianLight,
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderWithAdd(int trackCount) {
    return SliverToBoxAdapter(
      child: Container(
        color: isDark ? LXColors.surface : LXColors.surfaceLight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'My Tracks',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: isDark ? LXColors.text : LXColors.obsidianLight,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline, color: LXColors.electricBlue),
                tooltip: 'Upload new track',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const UploadScreen(onPublished: () => _loadUploadedTracks())),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTracksList(List<Track> tracks, bool isDark, ColorScheme colorScheme) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final t = tracks[index];
          return _TrackListTile(t, player: widget.player, isDark: isDark);
        },
        childCount: tracks.length,
      ),
    );
  }

  Widget _buildEmptySection(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.music_note_rounded,
              size: 64,
              color: isDark ? LXColors.muted : LXColors.textMuted,
            ),
            const SizedBox(height: 16),
            Text(
              'No tracks yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? LXColors.muted : LXColors.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Upload your first track to start building your library.',
              style: TextStyle(
                color: isDark ? LXColors.muted : LXColors.textMuted,
                fontSize: 14,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const UploadScreen(onPublished: (_) => _loadUploadedTracks())),
              ),
              icon: const Icon(Icons.upload_rounded),
              label: const Text('Upload First Track'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceSection(bool isDark) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Audio on this device',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? LXColors.muted : LXColors.mutedLight,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Scan audio stored on this device. Files stay on your device and are never auto-uploaded.',
              style: TextStyle(
                color: LXColors.muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _scanDeviceAudio,
              icon: const Icon(Icons.remove),
              label: const Text('Scan Device Audio'),
              style: ElevatedButton.styleFrom(
                foregroundColor: LXColors.obsidian,
                backgroundColor: Colors.transparent,
                side: BorderSide(color: LXColors.electricBlue),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadedSection(AppState app, bool isDark) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Tracks',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? LXColors.muted : LXColors.mutedLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${_tracks.length} track${_tracks.length == 1 ? '' : 's'}',
              style: TextStyle(
                color: isDark ? LXColors.muted : LXColors.mutedLight,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),
            // Empty state for uploaded tracks
            if (_tracks.isEmpty)
              const Text(
                'No uploaded tracks yet. Upload original music to start your catalog.',
                style: TextStyle(color: LXColors.muted, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }
}

class _TrackListTile extends StatelessWidget {
  final Track track;
  final PlayerService player;
  final bool isDark;
  const _TrackListTile(this.track, {required this.player, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final isLiked = app.isLiked(track.id);
    final isCurrent = player.current?.id == track.id;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: const LinearGradient(colors: [LXColors.electricBlue, LXColors.electricIndigo]),
          ),
          child: const Icon(Icons.music_note, color: Colors.white),
        ),
        title: Text(
          track.title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: isDark ? LXColors.text : LXColors.obsidianLight,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
        subtitle: Text(
          '${track.artistName} · ${track.genre?.isNotEmpty == true ? track.genre : 'Original'}',
          style: TextStyle(
            color: isDark ? LXColors.muted : LXColors.mutedLight,
            fontSize: 11,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
        trailing: IconButton(
          tooltip: 'Play',
          onPressed: () {
            app.recordPlay(track);
            widget.player.playTrack(track, list: [track], at: 0);
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: widget.player, child: PlayerScreen(track: track))),
            );
          },
          icon: Icon(
            isCurrent && player.playing ? Icons.pause_circle : Icons.play_circle,
            color: isCurrent ? LXColors.electricBlue : LXColors.muted,
            size: 22,
          ),
        ),
        onTap: () {
          app.recordPlay(track);
          widget.player.playTrack(track, list: [track], at: 0);
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: widget.player, child: PlayerScreen(track: track))),
          );
        },
      ),
    );
  }
}