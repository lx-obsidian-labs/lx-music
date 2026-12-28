import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/player_service.dart';
import '../theme.dart';
import 'feed_screen.dart';
import 'discover_screen.dart';
import 'upload_screen.dart';
import 'activity_screen.dart';
import 'profile_screen.dart';
import 'player_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int idx = 0;
  late final PlayerService player;

  @override
  void initState() {
    super.initState();
    player = PlayerService();
    player.init();
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      FeedScreen(player: player),
      DiscoverScreen(player: player),
      UploadScreen(onPublished: () => setState(() => idx = 0)),
      const ActivityScreen(),
      ProfileScreen(player: player),
    ];

    return ChangeNotifierProvider.value(
      value: player,
      child: Scaffold(
        body: IndexedStack(index: idx, children: pages),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            color: Color(0xFF0E1017),
            border: Border(top: BorderSide(color: LXColors.border, width: 0.7)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _MiniPlayer(),
              NavigationBar(
                selectedIndex: idx,
                onDestinationSelected: (i) => setState(() => idx = i),
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
                  NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore_rounded), label: 'Discover'),
                  NavigationDestination(icon: Icon(Icons.add_rounded), selectedIcon: Icon(Icons.add_circle_rounded), label: 'Upload'),
                  NavigationDestination(icon: Icon(Icons.notifications_none_rounded), selectedIcon: Icon(Icons.notifications_rounded), label: 'Activity'),
                  NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profile'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniPlayer extends StatelessWidget {
  const _MiniPlayer();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlayerService>();
    final t = p.current;
    if (t == null) return const SizedBox.shrink();
    final durationMs = p.duration.inMilliseconds;
    final progress = durationMs <= 0 ? 0.0 : (p.position.inMilliseconds / durationMs).clamp(0.0, 1.0).toDouble();

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 3),
      child: Material(
        color: LXColors.surface2,
        borderRadius: BorderRadius.circular(17),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: p, child: PlayerScreen(track: t))),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 9, 6, 8),
                child: Row(
                  children: [
                    Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(colors: [LXColors.electricBlue, Color(0xFF253A70), Color(0xFF171B29)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      ),
                      child: const Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 23),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                          const SizedBox(height: 2),
                          Text(t.artistName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: LXColors.muted, fontSize: 11)),
                        ],
                      ),
                    ),
                    IconButton(tooltip: p.playing ? 'Pause' : 'Play', visualDensity: VisualDensity.compact, onPressed: p.toggle,
                      icon: Icon(p.playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: LXColors.text, size: 25)),
                    IconButton(tooltip: 'Next track', visualDensity: VisualDensity.compact, onPressed: p.next,
                      icon: const Icon(Icons.skip_next_rounded, color: LXColors.muted, size: 24)),
                  ],
                ),
              ),
              LinearProgressIndicator(
                value: progress, minHeight: 2, backgroundColor: LXColors.surface3,
                valueColor: const AlwaysStoppedAnimation<Color>(LXColors.electricBlue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
