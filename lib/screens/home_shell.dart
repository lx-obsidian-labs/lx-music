import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/player_service.dart';
import '../theme.dart';
import 'feed_screen.dart';
import 'search_screen.dart';
import 'library_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int idx = 0;
  final PlayerService player = PlayerService.instance;

  @override
  void initState() {
    super.initState();
    player.init();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return ChangeNotifierProvider.value(
      value: player,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(index: idx, children: [
            // Home screen - feed with horizontal discovery rails
            FeedScreen(player: player),
            // Search screen
            SearchScreen(),
            // Library screen - user's uploaded tracks and device audio
            LibraryScreen(player: player),
          ]),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: isDark ? LXColors.obsidian : LXColors.obsidianLight,
            border: Border(top: BorderSide(color: LXColors.border, width: 1)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Mini player above tab bar (the "consequential component")
                  _MiniPlayerHeight(),
                  const SizedBox(height: 4),
                  // Navigation bar with 3 tabs
                  NavigationBar(
                    height: 50,
                    onDestinationSelected: (i) => setState(() => idx = i),
                    selectedIndex: idx,
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home),
                        label: 'Home',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.search_outlined),
                        selectedIcon: Icon(Icons.search),
                        label: 'Search',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.library_outlined),
                        selectedIcon: Icon(Icons.library),
                        label: 'Library',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Height-adaptive mini player - 56px when collapsed, expands when tapped
class _MiniPlayerHeight extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerService>();
    final track = player.current;

    return Container(
      height: 56,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? LXColors.surface : LXColors.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: track == null
            ? _buildEmptyState()
            : _buildPlayingState(context, track),
      ),
    );
  }

  Widget _buildEmptyState() {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colorScheme.surfaceVariant,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.music_note, color: Colors.white54, size: 20),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'Nothing playing yet',
            style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayingState(BuildContext context, Track track) {
    final isPlaying = player.playing;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        // Artwork thumbnail
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: track.artworkPath.isNotEmpty
              ? Image.network(
                  track.artworkPath,
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 40,
                    height: 40,
                    color: colorScheme.surfaceVariant,
                    child: const Icon(Icons.music_note,
                        color: Colors.white54, size: 20),
                  ),
                )
              : Container(
                  width: 40,
                  height: 40,
                  color: colorScheme.surfaceVariant,
                  child: const Icon(Icons.music_note,
                      color: Colors.white54, size: 20),
                ),
        ),
        const SizedBox(width: 12),
        // Track info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: isDark ? LXColors.text : LXColors.obsidianLight,
                ),
              ),
              Text(
                track.artistName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: isDark ? LXColors.muted : LXColors.mutedLight,
                ),
              ),
            ],
          ),
        ),
        // Play/pause button - primary control (largest)
        IconButton(
          icon: Icon(
            isPlaying ? Icons.pause : Icons.play_arrow,
            size: 24,
            color: colorScheme.primary,
          ),
          onPressed: player.toggle,
          tooltip: isPlaying ? 'Pause' : 'Play',
        ),
      ],
    );
  }
}