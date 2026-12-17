import os
base = r"C:\Users\KAIRO VILANE NATHAN\.openmausbot\workspaces\d4921155-834b-4c6c-84f2-9cde2081e311\apps\lx-music\lib\screens"
def w(name, s): open(os.path.join(base,name),'w',encoding='utf-8').write(s)

w('feed_screen.dart', r"""import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../services/player_service.dart';
import '../models/models.dart';
import '../theme.dart';
import 'comments_sheet.dart';
import 'player_screen.dart';

class FeedScreen extends StatefulWidget { final PlayerService player; const FeedScreen({super.key, required this.player}); @override State<FeedScreen> createState()=>_FeedScreenState(); }
class _FeedScreenState extends State<FeedScreen> {
  @override void initState(){ super.initState(); WidgetsBinding.instance.addPostFrameCallback((_)=>context.read<AppState>().refresh()); }
  @override Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final tracks = app.feed;
    return Scaffold(
      appBar: AppBar(title: const Text('LX Music', style: TextStyle(fontWeight: FontWeight.w800)), actions:[IconButton(onPressed: ()=>app.refresh(), icon: const Icon(Icons.refresh))]),
      body: tracks.isEmpty ? const _EmptyFeed() : PageView.builder(
        scrollDirection: Axis.vertical,
        itemCount: tracks.length,
        onPageChanged: (i){ final t=tracks[i]; widget.player.playTrack(t, list: tracks, at:i); app.recordPlay(t); },
        itemBuilder: (context, i){ final t=tracks[i]; return _FeedCard(track:t, player:widget.player); },
      ),
    );
  }
}
class _EmptyFeed extends StatelessWidget { const _EmptyFeed(); @override Widget build(BuildContext context){ return Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: const [
  Icon(Icons.graphic_eq_rounded, size: 72, color: LXColors.electricBlue),
  SizedBox(height: 16), Text('No music yet', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
  SizedBox(height: 8), Text('When artists upload owned music, it appears here in a vertical discovery feed. Be the first to upload from the Upload tab.', textAlign: TextAlign.center, style: TextStyle(color: LXColors.muted)),
]))); }}

class _FeedCard extends StatelessWidget {
  final Track track; final PlayerService player; const _FeedCard({required this.track, required this.player});
  @override Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Stack(fit: StackFit.expand, children:[
      Container(decoration: const BoxDecoration(gradient: LinearGradient(colors:[Color(0xFF12121A), Color(0xFF0B0B0F), Color(0xFF16213A)], begin: Alignment.topCenter, end: Alignment.bottomCenter))),
      Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children:[
        Container(width: 220, height: 220, decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), gradient: const LinearGradient(colors:[Color(0xFF2E6BFF),Color(0xFF111827)]), boxShadow: const [BoxShadow(color: Color(0x442E6BFF), blurRadius: 40, offset: Offset(0,20))]),
          child: const Icon(Icons.album_rounded, size: 120, color: Colors.white70)),
        const SizedBox(height: 24),
        Text(track.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(track.artistName, style: const TextStyle(color: LXColors.muted, fontSize: 16)),
        const SizedBox(height: 8),
        Container(padding: const EdgeInsets.symmetric(horizontal:10, vertical:6), decoration: BoxDecoration(color: LXColors.surface2, borderRadius: BorderRadius.circular(20), border: Border.all(color: LXColors.border)),
          child: Text(track.genre?.isNotEmpty==true ? track.genre! : 'Original', style: const TextStyle(color: LXColors.muted, fontSize: 12))),
      ]))),
      Positioned(right: 16, bottom: 120, child: Column(children:[
        FutureBuilder<bool>(future: app.isLiked(track), builder: (c,s){ final liked=s.data==true; return _Action(icon: liked?Icons.favorite:Icons.favorite_border, label:'Like', color: liked?LXColors.danger:Colors.white, onTap: ()=>app.toggleLike(track)); }),
        const SizedBox(height: 16),
        FutureBuilder<bool>(future: app.isFollowingArtist(track.artistProfileId), builder: (c,s){ final f=s.data==true; return _Action(icon: f?Icons.person_remove:Icons.person_add_alt_1, label: f?'Following':'Follow', onTap: ()=>app.toggleFollowArtist(track.artistProfileId)); }),
        const SizedBox(height: 16),
        _Action(icon: Icons.mode_comment_outlined, label:'Comment', onTap: ()=>showModalBottomSheet(context: context, isScrollControlled:true, backgroundColor: LXColors.surface, builder: (_)=>ChangeNotifierProvider.value(value: app, child: CommentsSheet(track: track)))),
        const SizedBox(height: 16),
        _Action(icon: Icons.playlist_add, label:'Playlist', onTap: ()=>_addToPlaylist(context, app, track)),
      ])),
      Positioned(left: 16, right: 90, bottom: 28, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[const Icon(Icons.verified, color: LXColors.electricBlue, size: 18), const SizedBox(width:6), Text(track.artistName, style: const TextStyle(fontWeight: FontWeight.w700))]),
        const SizedBox(height: 6),
        Text(track.description ?? 'Original music on LX Music. Owned/licensed upload.', maxLines:2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: LXColors.muted)),
        const SizedBox(height: 10),
        Row(children:[
          IconButton(onPressed: ()=>player.playTrack(track), icon: const Icon(Icons.play_arrow_rounded)),
          IconButton(onPressed: ()=>player.toggle(), icon: Icon(player.playing && player.current?.id==track.id ? Icons.pause_rounded : Icons.play_circle_fill_rounded, color: LXColors.electricBlue)),
          IconButton(onPressed: ()=>Navigator.of(context).push(MaterialPageRoute(builder: (_)=>ChangeNotifierProvider.value(value: player, child: PlayerScreen(track: track)))), icon: const Icon(Icons.open_in_full_rounded)),
          const Spacer(),
          Text('${track.plays} plays', style: const TextStyle(color: LXColors.muted, fontSize: 12)),
        ])
      ])),
    ]);
  }
}
class _Action extends StatelessWidget { final IconData icon; final String label; final VoidCallback onTap; final Color color; const _Action({required this.icon, required this.label, required this.onTap, this.color=Colors.white});
  @override Widget build(BuildContext context){ return InkWell(onTap:onTap, child: Column(children:[Icon(icon,color:color,size:30), const SizedBox(height:4), Text(label, style: const TextStyle(fontSize:11,color:LXColors.muted))])); }}

Future<void> _addToPlaylist(BuildContext context, AppState app, Track track) async {
  final pls = await app.playlists();
  if (!context.mounted) return;
  showModalBottomSheet(context: context, backgroundColor: LXColors.surface, builder: (c)=>SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children:[
    const Text('Add to playlist', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
    const SizedBox(height: 8),
    if (pls.isEmpty) const Text('No playlists yet. Create one from Profile.', style: TextStyle(color: LXColors.muted)),
    ...pls.map((p)=>ListTile(title: Text(p['name'] as String), onTap: () async { await app.addToPlaylist(p['id'] as String, track.id); if (c.mounted) Navigator.pop(c); })),
  ]))));
}
""")

w('comments_sheet.dart', r"""import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';

class CommentsSheet extends StatefulWidget { final Track track; const CommentsSheet({super.key, required this.track}); @override State<CommentsSheet> createState()=>_CommentsSheetState(); }
class _CommentsSheetState extends State<CommentsSheet> {
  final ctrl = TextEditingController();
  @override Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(height: 420, child: Column(children:[
        const SizedBox(height: 8), Container(width: 40, height: 4, decoration: BoxDecoration(color: LXColors.border, borderRadius: BorderRadius.circular(4))),
        const SizedBox(height: 12), const Text('Comments', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        Expanded(child: FutureBuilder<List<Comment>>(future: app.comments(widget.track), builder: (c,s){
          final items = s.data ?? [];
          if (items.isEmpty) return const Center(child: Text('No comments yet. Start the conversation.', style: TextStyle(color: LXColors.muted)));
          return ListView.builder(itemCount: items.length, itemBuilder: (c,i){ final m=items[i]; return ListTile(leading: const CircleAvatar(backgroundColor: LXColors.surface2, child: Icon(Icons.person, color: LXColors.muted)), title: Text(m.username, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text(m.text)); });
        })),
        Padding(padding: const EdgeInsets.all(12), child: Row(children:[
          Expanded(child: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'Add a comment...'))),
          const SizedBox(width: 8),
          IconButton(icon: const Icon(Icons.send_rounded, color: LXColors.electricBlue), onPressed: () async { await app.addComment(widget.track, ctrl.text); ctrl.clear(); setState((){}); })
        ]))
      ])),
    );
  }
}
""")
print('ok')
