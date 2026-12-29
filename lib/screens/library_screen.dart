import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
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
  final OnAudioQuery _audioQuery = OnAudioQuery();
  List<SongModel> songs = [];
  bool loading = false;
  String? msg;
  bool hasPermission = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    var status = await Permission.audio.status;
    if (!status.isGranted) status = await Permission.audio.request();
    if (!status.isGranted) {
      final s2 = await Permission.storage.request();
      hasPermission = s2.isGranted;
    } else {
      hasPermission = status.isGranted;
    }
    if (mounted) setState(() {});
    if (hasPermission) await _scan();
  }

  Future<void> _scan() async {
    setState(() { loading = true; msg = null; });
    try {
      final res = await _audioQuery.querySongs(
        sortType: SongSortType.DATE_ADDED,
        orderType: OrderType.DESC_OR_GREATER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );
      if (!mounted) return;
      setState(() {
        songs = res;
        loading = false;
        msg = res.isEmpty ? 'No local audio files found on this device.' : null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        msg = 'Could not scan device music.';
      });
    }
  }

  List<Track> _asTracks() {
    return songs
        .map((x) => Track(
              id: 'local_${x.id}',
              ownerUserId: 'local',
              artistName: x.artist ?? 'Unknown artist',
              artistProfileId: 'local',
              title: x.title,
              genre: x.genre,
              description: 'Local device file (not uploaded)',
              filePath: x.data,
              artworkPath: null,
              durationMs: x.duration ?? 0,
              fingerprint: 'local_${x.id}',
              status: 'local',
              ownershipDeclaration: 'local',
              createdAt: DateTime.now(),
            ))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final tracks = _asTracks();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Local library'),
        actions: [IconButton(tooltip: 'Rescan', onPressed: hasPermission ? _scan : _check, icon: const Icon(Icons.refresh))],
      ),
      body: !hasPermission
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.folder_open, size: 64, color: LXColors.muted),
                    const SizedBox(height: 12),
                    Text(
                      'Allow audio access to scan music on your device. Local files stay on your device and are never auto-uploaded to LX Music.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: LXColors.muted, height: 1.4),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: _check, child: const Text('Grant permission & scan')),
                  ],
                ),
              ),
            )
          : loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text('${songs.length} local track${songs.length == 1 ? '' : 's'}', style: const TextStyle(color: LXColors.muted)),
                    const SizedBox(height: 4),
                    const Text('Local-only playback. Nothing is uploaded automatically.', style: TextStyle(color: LXColors.muted, fontSize: 12)),
                    const SizedBox(height: 8),
                    if (msg != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(msg!, style: const TextStyle(color: LXColors.muted))),
                    ...List.generate(songs.length, (i) {
                      final s = songs[i];
                      final t = tracks[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0x8B5CF6)]),
                            ),
                            child: const Icon(Icons.library_music_rounded, color: Colors.white),
                          ),
                          title: Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text('${s.artist ?? 'Unknown artist'} · ${s.album ?? 'Unknown album'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: LXColors.muted)),
                          trailing: IconButton(
                            tooltip: 'Play local track',
                            icon: const Icon(Icons.play_arrow_rounded, color: LXColors.electricBlue),
                            onPressed: () {
                              widget.player.playTrack(t, list: tracks, at: i);
                              Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: widget.player, child: PlayerScreen(track: t))));
                            },
                          ),
                          onTap: () {
                            widget.player.playTrack(t, list: tracks, at: i);
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: widget.player, child: PlayerScreen(track: t))));
                          },
                        ),
                      );
                    }),
                  ],
                ),
    );
  }
}