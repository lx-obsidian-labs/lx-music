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

class HomeShell extends StatefulWidget { const HomeShell({super.key}); @override State<HomeShell> createState()=>_HomeShellState(); }
class _HomeShellState extends State<HomeShell> {
  int idx = 0;
  late final PlayerService player;
  @override void initState(){ super.initState(); player = PlayerService(); player.init(); }
  @override void dispose(){ player.dispose(); super.dispose(); }

  @override Widget build(BuildContext context) {
    final pages = [
      FeedScreen(player: player),
      DiscoverScreen(player: player),
      UploadScreen(onPublished: ()=>setState(()=>idx=0)),
      ActivityScreen(),
      ProfileScreen(player: player),
    ];
    return ChangeNotifierProvider.value(value: player, child: Scaffold(
      body: pages[idx],
      bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children:[
        const _MiniPlayer(),
        NavigationBar(
          backgroundColor: LXColors.obsidian,
          selectedIndex: idx,
          onDestinationSelected: (i)=>setState(()=>idx=i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label:'Home'),
            NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label:'Discover'),
            NavigationDestination(icon: Icon(Icons.add_circle_outline), selectedIcon: Icon(Icons.add_circle), label:'Upload'),
            NavigationDestination(icon: Icon(Icons.notifications_outlined), selectedIcon: Icon(Icons.notifications), label:'Activity'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label:'Profile'),
          ],
        ),
      ]),
    ));
  }
}

class _MiniPlayer extends StatelessWidget {
  const _MiniPlayer();
  @override Widget build(BuildContext context) {
    final p = context.watch<PlayerService>();
    final t = p.current;
    if (t == null) return const SizedBox.shrink();
    return GestureDetector(
      onTap: ()=>Navigator.of(context).push(MaterialPageRoute(builder: (_)=>ChangeNotifierProvider.value(value:p, child: PlayerScreen(track: t)))),
      child: Container(
        height: 68, margin: const EdgeInsets.fromLTRB(8,0,8,8), padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: LXColors.surface3,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: LXColors.border),
        ),
        child: Row(children:[
          Container(
            width: 44, height: 44, decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0x8B5CF6)]),
            ),
            child: const Icon(Icons.music_note, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children:[
            Text(t.title, maxLines:1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            Text(t.artistName, maxLines:1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: LXColors.textMuted, fontSize: 10)),
          ])),
          IconButton(
            icon: Icon(p.playing?Icons.pause_circle_filled:Icons.play_circle_filled, color: LXColors.electricBlue, size: 32),
            onPressed: p.toggle,
          ),
          IconButton(icon: const Icon(Icons.skip_next_rounded), onPressed: p.next, color: LXColors.muted),
        ]),
      ),
    );
  }
}