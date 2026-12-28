import 'package:flutter/material.dart';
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
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AppState>().refreshRemoteCatalogue();
    });
  }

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
            icon: const Icon(Icons.music_note),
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
              prefixIcon: const Icon(Icons.search),
              suffixIcon: q.text.isEmpty
                  ? IconButton(icon: const Icon(Icons.arrow_forward), tooltip: 'Search', onPressed: () => _runSearch(q.text))
                  : IconButton(icon: const Icon(Icons.close), tooltip: 'Clear', onPressed: () { q.clear(); setState(() { searched = false; results = []; }); }),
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
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      FutureBuilder<bool>(
                        future: app.isFavorite(t),
                        builder: (context, snapshot) => IconButton(
                          tooltip: snapshot.data == true ? 'Remove from favourites' : 'Add to favourites',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => app.toggleFavorite(t),
                          icon: Icon(snapshot.data == true ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: snapshot.data == true ? LXColors.electricBlue : LXColors.muted, size: 20),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Play',
                        icon: Container(width: 38, height: 38, decoration: BoxDecoration(color: LXColors.electricBlue.withValues(alpha: 0.13), shape: BoxShape.circle), child: const Icon(Icons.play_arrow, color: LXColors.electricBlue, size: 23)),
                        onPressed: () {
                          widget.player.playTrack(t, list: source, at: source.indexOf(t));
                          app.recordPlay(t);
                          Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: widget.player, child: PlayerScreen(track: t))));
                        },
                      ),
                    ]),
                    onTap: () {
                      widget.player.playTrack(t, list: source, at: source.indexOf(t));
                      app.recordPlay(t);
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: widget.player, child: PlayerScreen(track: t))));
                    },
                  ),
                )),
          if (!searched) ...[
            const SizedBox(height: 28),
            Row(children: [
              const Expanded(child: Text('LX Music online', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18))),
              IconButton(
                tooltip: 'Refresh online catalogue',
                onPressed: app.remoteLoading ? null : () => app.refreshRemoteCatalogue(),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ]),
            const Text('Approved music from the shared LX Music catalogue.', style: TextStyle(color: LXColors.muted, fontSize: 12)),
            const SizedBox(height: 10),
            if (app.remoteLoading && app.remoteCatalogue.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.all(18), child: CircularProgressIndicator()))
            else if (app.remoteCatalogueError != null && app.remoteCatalogue.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(app.remoteCatalogueError!, style: const TextStyle(color: LXColors.muted), textAlign: TextAlign.center),
              )
            else if (app.remoteCatalogue.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('No approved online tracks are available yet.', style: TextStyle(color: LXColors.muted)),
              )
            else
              ...app.remoteCatalogue.map((t) => Card(
                child: ListTile(
                  leading: SizedBox(width: 56, height: 56, child: TrackArtwork(trackId: t.id, artworkPath: t.artworkPath, radius: 13, compact: true)),
                  title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${t.artistName} · ${t.genre?.isNotEmpty == true ? t.genre : 'Original'} · ${t.plays} plays', style: const TextStyle(color: LXColors.muted)),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    FutureBuilder<bool>(
                      future: app.isFavorite(t),
                      builder: (context, snapshot) => IconButton(
                        tooltip: snapshot.data == true ? 'Remove from favourites' : 'Add to favourites',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => app.toggleFavorite(t),
                        icon: Icon(snapshot.data == true ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: snapshot.data == true ? LXColors.electricBlue : LXColors.muted, size: 20),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Play online track',
                      icon: const Icon(Icons.play_circle_fill_rounded, color: LXColors.electricBlue, size: 32),
                      onPressed: () {
                        widget.player.playTrack(t, list: app.remoteCatalogue, at: app.remoteCatalogue.indexOf(t));
                        app.recordPlay(t);
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: widget.player, child: PlayerScreen(track: t))));
                      },
                    ),
                  ]),
                  onTap: () {
                    widget.player.playTrack(t, list: app.remoteCatalogue, at: app.remoteCatalogue.indexOf(t));
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: widget.player, child: PlayerScreen(track: t))));
                  },
                ),
              )),
            if (app.remoteCatalogueError != null && app.remoteCatalogue.isNotEmpty)
              Text(app.remoteCatalogueError!, style: const TextStyle(color: LXColors.muted, fontSize: 11)),
          ],
          const SizedBox(height: 24),
          const Text('Local device files stay on your device and are never auto-uploaded.', style: TextStyle(color: LXColors.muted, fontSize: 12), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
