import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../services/player_service.dart';
import '../models/models.dart';
import '../theme.dart';
import 'player_screen.dart';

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
  String? searchError;

  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  Future<void> _runSearch(String v) async {
    final query = v.trim();
    if (query.isEmpty) {
      setState(() {
        searched = false;
        results = [];
        searchError = null;
      });
      return;
    }
    setState(() {
      searching = true;
      searched = true;
      searchError = null;
    });
    try {
      final r = await context.read<AppState>().search(query);
      if (!mounted) return;
      setState(() => results = r);
    } catch (_) {
      if (!mounted) return;
      setState(() => searchError = 'Search failed. Please try again.');
    } finally {
      if (mounted) setState(() => searching = false);
    }
  }

  void _clear() {
    q.clear();
    setState(() {
      searched = false;
      results = [];
      searchError = null;
    });
  }

  void _play(Track t, List<Track> source, AppState app) {
    final i = source.indexWhere((x) => x.id == t.id);
    widget.player.playTrack(t, list: source, at: i < 0 ? 0 : i);
    app.recordPlay(t);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final source = searched ? results : app.feed;
    return Scaffold(
      appBar: AppBar(title: const Text('Discover', style: TextStyle(fontWeight: FontWeight.w800))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: q,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              onSubmitted: _runSearch,
              decoration: InputDecoration(
                hintText: 'Search tracks, artists, genres',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (q.text.isNotEmpty)
                      IconButton(icon: const Icon(Icons.clear), tooltip: 'Clear', onPressed: _clear),
                    IconButton(
                      icon: const Icon(Icons.arrow_forward),
                      tooltip: 'Search',
                      onPressed: () => _runSearch(q.text),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  searched ? 'Results' : 'Trending & latest',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: LXColors.text),
                ),
                const Spacer(),
                if (searched) TextButton(onPressed: _clear, child: const Text('Clear')),
              ],
            ),
            const SizedBox(height: 8),
            if ((app.loading && !searched) || searching)
              const Padding(padding: EdgeInsets.only(top: 40), child: Center(child: CircularProgressIndicator()))
            else if (searchError != null)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Center(child: Text(searchError!, style: const TextStyle(color: LXColors.danger))),
              )
            else if (source.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Center(
                  child: Text(
                    searched
                        ? 'No tracks matched "${q.text.trim()}". Try a different title, artist, or genre.'
                        : 'No tracks found yet. Upload original music to start the catalog.',
                    style: const TextStyle(color: LXColors.muted),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              ...source.map((t) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: const LinearGradient(
                            colors: [LXColors.electricBlue, LXColors.electricIndigo],
                          ),
                        ),
                        child: const Icon(Icons.music_note, color: Colors.white),
                      ),
                      title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w700, color: LXColors.text)),
                      subtitle: Text(
                        '${t.artistName}  ·  ${t.genre?.isNotEmpty == true ? t.genre : 'Original'}  ·  ${t.plays} plays',
                        style: const TextStyle(color: LXColors.muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () {
                        _play(t, source, app);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ChangeNotifierProvider.value(value: widget.player, child: PlayerScreen(track: t)),
                          ),
                        );
                      },
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}
