import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/player_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/track_artwork.dart';
import 'player_screen.dart';

class LibraryScreen extends StatefulWidget {
  final PlayerService player;
  const LibraryScreen({super.key, required this.player});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final OnAudioQuery _audioQuery = OnAudioQuery();
  List<SongModel> songs = [];
  List<Track> favorites = [];
  List<Track> recent = [];
  bool loadingDevice = false;
  bool loadingCollections = true;
  String? deviceMessage;
  bool hasPermission = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _refreshCollections();
        _checkPermission();
      }
    });
  }

  Future<void> _refreshCollections() async {
    final app = context.read<AppState>();
    final values = await Future.wait([app.favoriteTracks(), app.recentTracks()]);
    if (!mounted) return;
    setState(() {
      favorites = values[0];
      recent = values[1];
      loadingCollections = false;
    });
  }

  Future<void> _checkPermission() async {
    var status = await Permission.audio.status;
    if (!status.isGranted) status = await Permission.audio.request();
    if (!status.isGranted) {
      final legacy = await Permission.storage.request();
      hasPermission = legacy.isGranted;
    } else {
      hasPermission = true;
    }
    if (mounted) setState(() {});
    if (hasPermission) await _scanDevice();
  }

  Future<void> _scanDevice() async {
    if (!hasPermission) return;
    setState(() {
      loadingDevice = true;
      deviceMessage = null;
    });
    try {
      final result = await _audioQuery.querySongs(
        sortType: SongSortType.DATE_ADDED,
        orderType: OrderType.DESC_OR_GREATER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );
      if (!mounted) return;
      setState(() {
        songs = result;
        loadingDevice = false;
        deviceMessage = result.isEmpty ? 'No local audio files found on this device.' : null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loadingDevice = false;
        deviceMessage = 'Could not scan device music. Check audio permission and try again.';
      });
    }
  }

  List<Track> _deviceTracks() => songs.map((song) => Track(
    id: 'local_${song.id}',
    ownerUserId: 'local',
    artistName: song.artist ?? 'Unknown artist',
    artistProfileId: 'local',
    title: song.title,
    genre: song.genre,
    description: 'Local device file (not uploaded)',
    filePath: song.data,
    durationMs: song.duration ?? 0,
    fingerprint: 'local_${song.id}',
    status: 'local',
    ownershipDeclaration: 'local',
    createdAt: DateTime.fromMillisecondsSinceEpoch(song.dateAdded * 1000),
  )).toList();

  Future<void> _play(Track track, List<Track> source) async {
    final index = source.indexWhere((item) => item.id == track.id);
    await widget.player.playTrack(track, list: source, at: index < 0 ? 0 : index);
    if (mounted) {
      await context.read<AppState>().recordPlay(track);
      await _refreshCollections();
      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: widget.player,
          child: PlayerScreen(track: track),
        ),
      ));
    }
  }

  Future<void> _toggleFavorite(Track track) async {
    await context.read<AppState>().toggleFavorite(track);
    await _refreshCollections();
  }

  Widget _trackTile(Track track, List<Track> source, {bool showFavorite = true}) {
    return Card(
      child: ListTile(
        leading: SizedBox(
          width: 52,
          height: 52,
          child: TrackArtwork(trackId: track.id, artworkPath: track.artworkPath, radius: 11, compact: true),
        ),
        title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(track.artistName, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: LXColors.muted, fontSize: 12)),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (showFavorite)
            FutureBuilder<bool>(
              future: context.read<AppState>().isFavorite(track),
              builder: (context, snapshot) => IconButton(
                tooltip: snapshot.data == true ? 'Remove from favourites' : 'Add to favourites',
                visualDensity: VisualDensity.compact,
                onPressed: () => _toggleFavorite(track),
                icon: Icon(
                  snapshot.data == true ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: snapshot.data == true ? LXColors.electricBlue : LXColors.muted,
                  size: 20,
                ),
              ),
            ),
          IconButton(
            tooltip: 'Play track',
            visualDensity: VisualDensity.compact,
            onPressed: () => _play(track, source),
            icon: const Icon(Icons.play_circle_fill_rounded, color: LXColors.electricBlue, size: 30),
          ),
        ]),
        onTap: () => _play(track, source),
      ),
    );
  }

  Widget _emptyState(IconData icon, String title, String detail) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 56),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 48, color: LXColors.muted),
      const SizedBox(height: 14),
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 7),
      Text(detail, textAlign: TextAlign.center,
        style: const TextStyle(color: LXColors.muted, height: 1.45, fontSize: 12)),
    ]),
  );

  Widget _favoritesTab() {
    if (loadingCollections) return const Center(child: CircularProgressIndicator());
    if (favorites.isEmpty) {
      return _emptyState(Icons.favorite_border_rounded, 'Your favourites live here',
        'Save tracks with the heart button. Your collection stays on this device.');
    }
    return RefreshIndicator(
      onRefresh: _refreshCollections,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Text('${favorites.length} saved track${favorites.length == 1 ? '' : 's'}',
            style: const TextStyle(color: LXColors.muted, fontSize: 12)),
          const SizedBox(height: 8),
          ...favorites.map((track) => _trackTile(track, favorites)),
        ],
      ),
    );
  }

  Widget _recentTab() {
    if (loadingCollections) return const Center(child: CircularProgressIndicator());
    if (recent.isEmpty) {
      return _emptyState(Icons.history_rounded, 'Nothing played yet',
        'Tracks you play in LX Music will appear here, including local and online music.');
    }
    return RefreshIndicator(
      onRefresh: _refreshCollections,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Row(children: [
            Expanded(child: Text('${recent.length} recently played',
              style: const TextStyle(color: LXColors.muted, fontSize: 12))),
            TextButton.icon(
              onPressed: () async {
                await context.read<AppState>().clearListeningHistory();
                await _refreshCollections();
              },
              icon: const Icon(Icons.delete_outline_rounded, size: 17),
              label: const Text('Clear history'),
            ),
          ]),
          const SizedBox(height: 8),
          ...recent.map((track) => _trackTile(track, recent)),
        ],
      ),
    );
  }

  Widget _deviceTab() {
    if (!hasPermission) {
      return Center(child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.folder_open_rounded, size: 54, color: LXColors.muted),
          const SizedBox(height: 14),
          const Text('Allow audio access to scan music on your device.',
            textAlign: TextAlign.center, style: TextStyle(color: LXColors.muted, height: 1.4)),
          const SizedBox(height: 14),
          ElevatedButton(onPressed: _checkPermission, child: const Text('Grant permission')),
        ]),
      ));
    }
    if (loadingDevice) return const Center(child: CircularProgressIndicator());
    final tracks = _deviceTracks();
    return RefreshIndicator(
      onRefresh: _scanDevice,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Text('${songs.length} local track${songs.length == 1 ? '' : 's'}',
            style: const TextStyle(color: LXColors.muted, fontSize: 12)),
          const SizedBox(height: 4),
          const Text('Local-only playback. Nothing is uploaded automatically.',
            style: TextStyle(color: LXColors.muted, fontSize: 11)),
          const SizedBox(height: 8),
          if (deviceMessage != null)
            Padding(padding: const EdgeInsets.all(18),
              child: Text(deviceMessage!, style: const TextStyle(color: LXColors.muted))),
          ...List.generate(tracks.length, (i) => _trackTile(tracks[i], tracks)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Your library'),
        actions: [
          IconButton(
            tooltip: 'Refresh library',
            onPressed: () async {
              await _refreshCollections();
              await _scanDevice();
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
        bottom: const TabBar(
          tabs: [
            Tab(icon: Icon(Icons.favorite_rounded, size: 18), text: 'Favourites'),
            Tab(icon: Icon(Icons.history_rounded, size: 18), text: 'Recent'),
            Tab(icon: Icon(Icons.phone_android_rounded, size: 18), text: 'On device'),
          ],
        ),
      ),
      body: TabBarView(children: [_favoritesTab(), _recentTab(), _deviceTab()]),
    ),
  );
}
