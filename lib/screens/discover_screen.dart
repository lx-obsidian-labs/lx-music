import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../services/player_service.dart';
import '../models/models.dart';
import '../theme.dart';
import 'player_screen.dart';
import 'library_screen.dart';
import '../widgets/track_artwork.dart';

class DiscoverScreen extends StatefulWidget {
  final PlayerService player;
  const DiscoverScreen({super.key, required this.player});
  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final q = TextEditingController();
  List<Track> results = [];
  bool searched = false;
  bool searching = false;

  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  Future<void> _runSearch(String v) async {
    setState(() { searching = true; searched = true; });
    final r = await context.read<AppState>().search(v.trim());
    if (!mounted) return;
    setState(() { results = r; searching = false; });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final source = searched ? results : app.feed;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover'),
        actions: [
          IconButton(
            icon: const Icon(PhosphorIcons.musicNotes()),
            tooltip: 'Local device library',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: widget.player, child: LibraryScreen(player: widget.player)))),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: q,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search tracks, artists, genres',
              prefixIcon: const Icon(PhosphorIcons.magnifyingGlass()),
              suffixIcon: q.text.isEmpty
                  ? IconButton(icon: const Icon(PhosphorIcons.arrowRight()), tooltip: 'Search', onPressed: () => _runSearch(q.text))
                  : IconButton(icon: const Icon(PhosphorIcons.x()), tooltip: 'Clear', onPressed: () { q.clear(); setState(() { searched = false; results = []; }); }),
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: _runSearch,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(searched ? 'Results' : 'Trending & latest', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              const Spacer(),
              if (searched) TextButton(onPressed: () { q.clear(); setState(() { searched = false; results = []; }); }, child: const Text('Clear')),
            ],
          ),
          const SizedBox(height: 8),
          if (searching)
            const Padding(padding: EdgeInsets.only(top: 40), child: Center(child: CircularProgressIndicator()))
          else if (source.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Text(
                  searched ? 'No tracks matched "${q.text.trim()}". Try a different title, artist, or genre.' : 'No tracks found yet. Upload original music to start the catalog.',
                  style: const TextStyle(color: LXColors.muted),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            ...source.map((t) => Card(
                  child: ListTile(
                    leading: SizedBox(width: 56, height: 56, child: TrackArtwork(trackId: t.id, artworkPath: t.artworkPath, radius: 13, compact: true)),
                    title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${t.artistName} · ${t.genre?.isNotEmpty == true ? t.genre : 'Original'} · ${t.plays} plays', style: const TextStyle(color: LXColors.muted)),
                    trailing: IconButton(
                      tooltip: 'Play',
                      icon: Container(width: 38, height: 38, decoration: BoxDecoration(color: LXColors.electricBlue.withValues(alpha: 0.13), shape: BoxShape.circle), child: const Icon(PhosphorIcons.play(PhosphorIconsStyle.fill), color: LXColors.electricBlue, size: 23)),
                      onPressed: () {
                        widget.player.playTrack(t, list: source, at: source.indexOf(t));
                        context.read<AppState>().recordPlay(t);
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: widget.player, child: PlayerScreen(track: t))));
                      },
                    ),
                    onTap: () {
                      widget.player.playTrack(t, list: source, at: source.indexOf(t));
                      context.read<AppState>().recordPlay(t);
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: widget.player, child: PlayerScreen(track: t))));
                    },
                  ),
                )),
          const SizedBox(height: 24),
          const Text('Local device files stay on your device and are never auto-uploaded.', style: TextStyle(color: LXColors.muted, fontSize: 12), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
