import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../services/player_service.dart';
import '../models/models.dart';
import '../theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _queryController = TextEditingController();
  String _query = '';
  bool _isSearching = false;
  bool _hasRecent = true;

  @override
  void initState() {
    super.initState();
    _hasRecent = true;
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _query = value);
    if (value.isEmpty) {
      setState(() => _isSearching = false);
      return;
    }
    // Debounced search trigger
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _performSearch(value);
    });
  }

  Timer? _debounce;

  Future<void> _performSearch(String query) async {
    setState(() => _isSearching = true);
    try {
      // TODO: Connect to actual search service
      // For now simulate with a short delay
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      debugPrint('Search error: $e');
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: _buildAppBar(context, isDark, colorScheme),
      body: _buildResults(),
    );
  }

  AppBar _buildAppBar(BuildContext context, bool isDark, ColorScheme colorScheme) {
    return AppBar(
      backgroundColor: Colors.transparent,
      foregroundColor: isDark ? LXColors.text : LXColors.obsidianLight,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, size: 20),
        onPressed: () {
          setState(() {
            _queryController.clear();
            _onSearchChanged('');
          });
        },
        tooltip: 'Cancel',
      ),
      title: _isSearching
          ? const CircularProgressIndicator(strokeColor: Colors.white)
          : TextField(
              controller: _queryController,
              onChanged: _onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Search for songs, artists, or albums...',
                isDense: true,
              ),
            ),
      actions: [
        if (!_isSearching)
          IconButton(
            icon: const Icon(Icons.cancel),
            onPressed: () {
              setState(() {
                _queryController.clear();
                _onSearchChanged('');
              });
            },
          ),
      ],
    );
  }

  Widget _buildResults() {
    if (_query.isEmpty) {
      return _buildEmptyState();
    }
    if (_isSearching) {
      return const Center(child: CircularProgressIndicator());
    }
    return _buildSearchResults(_query);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search,
            size: 64,
            color: Theme.of(context).brightness == Brightness.dark
                ? LXColors.muted
                : LXColors.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            'Enter search terms above',
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? LXColors.muted
                  : LXColors.textMuted,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Search for songs, artists, albums, or playlists',
            style: TextStyle(
              color: LXColors.muted,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(String query) {
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Search results',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        // Songs section
        _buildGroupedSection(
          title: 'Songs',
          icon: Icons.music_note,
          items: _buildMockSongs(),
          onTap: (track) {
            // Navigate to player or handle track selection
          },
        ),
        // Artists section
        _buildGroupedSection(
          title: 'Artists',
          icon: Icons.person,
          items: _buildMockArtists(),
          onTap: (artist) {
            // Navigate to artist profile
          },
        ),
        // Albums section
        _buildGroupedSection(
          title: 'Albums',
          icon: Icons.album,
          items: _buildMockAlbums(),
          onTap: (album) {
            // Navigate to album
          },
        ),
      ],
    );
  }

  Widget _buildGroupedSection({
    required String title,
    required IconData icon,
    required List<Widget> items,
    required void Function(dynamic) onTap,
  }) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: ListTile(
            leading: Icon(icon, size: 20, color: LXColors.muted),
            title: Text(
              _getItemTitle(items[index]),
              style: const TextStyle(fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            onTap: () => onTap(items[index]),
          ),
        ),
        childCount: items.length,
      ),
    );
  }

  String _getItemTitle(dynamic item) {
    // Generic title extraction - override per type
    return '${item}';
  }

  // Mock data for search results demonstration
  List<Widget> _buildMockSongs() {
    return [
      _buildResultItem('Blinding Lights', 'The Weeknd', Icons.music_note),
      _buildResultItem('Shape of You', 'Ed Sheeran', Icons.music_note),
      _buildResultItem('Sunset Vibes', 'Unknown Artist', Icons.music_note),
    ];
  }

  List<Widget> _buildMockArtists() {
    return [
      _buildResultItem('The Weeknd', Icons.person),
      _buildResultItem('Ed Sheeran', Icons.person),
      _buildResultItem('Drake', Icons.person),
    ];
  }

  List<Widget> _buildMockAlbums() {
    return [
      _buildResultItem('When We All Fall Asleep, Where Do We Go?', Icons.album),
      _buildResultItem('Divide', Icons.album),
      _buildResultItem('Honey', Icons.album),
    ];
  }

  Widget _buildResultItem(String title, String subtitle, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, overflow: TextOverflow.ellipsis, maxLines: 1),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(color: LXColors.muted, fontSize: 11, overflow: TextOverflow.ellipsis, maxLines: 1),
        ),
      ],
    );
  }
}