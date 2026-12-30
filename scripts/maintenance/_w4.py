import os
base = r"C:\Users\KAIRO VILANE NATHAN\.openmausbot\workspaces\d4921155-834b-4c6c-84f2-9cde2081e311\apps\lx-music\lib\screens"
def w(name, s): open(os.path.join(base,name),'w',encoding='utf-8').write(s)

w('player_screen.dart', r"""import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/player_service.dart';
import '../theme.dart';

class PlayerScreen extends StatelessWidget {
  final Track track; const PlayerScreen({super.key, required this.track});
  @override Widget build(BuildContext context) {
    final p = context.watch<PlayerService>();
    final t = p.current ?? track;
    final pos = p.position;
    final dur = p.duration.inMilliseconds == 0 ? const Duration(milliseconds: 1) : p.duration;
    final value = (pos.inMilliseconds / dur.inMilliseconds).clamp(0.0, 1.0);
    return Scaffold(
      appBar: AppBar(title: const Text('Now playing')),
      body: Padding(padding: const EdgeInsets.all(24), child: Column(children:[
        const SizedBox(height: 12),
        Container(width: 280, height: 280, decoration: BoxDecoration(borderRadius: BorderRadius.circular(32), gradient: const LinearGradient(colors:[Color(0xFF2E6BFF),Color(0xFF121826)])), child: const Icon(Icons.album_rounded, size: 140, color: Colors.white70)),
        const SizedBox(height: 28),
        Text(t.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(t.artistName, style: const TextStyle(color: LXColors.muted, fontSize: 16)),
        const SizedBox(height: 6),
        Text('Tagged artist profile: ${t.artistProfileId.substring(0,8)}… • ${t.status}', style: const TextStyle(color: LXColors.muted, fontSize: 12)),
        const SizedBox(height: 24),
        Slider(value: value, onChanged: (v){ final ms = (dur.inMilliseconds * v).toInt(); p.seek(Duration(milliseconds: ms)); }),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children:[Text(_fmt(pos), style: const TextStyle(color: LXColors.muted, fontSize: 12)), Text(_fmt(dur), style: const TextStyle(color: LXColors.muted, fontSize: 12))]),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.center, children:[
          IconButton(iconSize: 36, onPressed: p.prev, icon: const Icon(Icons.skip_previous_rounded)),
          const SizedBox(width: 12),
          Container(decoration: const BoxDecoration(color: LXColors.electricBlue, shape: BoxShape.circle), child: IconButton(iconSize: 40, onPressed: p.toggle, icon: Icon(p.playing?Icons.pause:Icons.play_arrow, color: Colors.white))),
          const SizedBox(width: 12),
          IconButton(iconSize: 36, onPressed: p.next, icon: const Icon(Icons.skip_next_rounded)),
        ]),
        const Spacer(),
        const Text('LX Music • Developed and powered by LX Obsidian Labs.', style: TextStyle(color: LXColors.muted, fontSize: 12), textAlign: TextAlign.center),
      ])),
    );
  }
  static String _fmt(Duration d){ final m=d.inMinutes.remainder(60).toString().padLeft(2,'0'); final s=d.inSeconds.remainder(60).toString().padLeft(2,'0'); return '$m:$s'; }
}
""")

w('profile_screen.dart', r"""import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../services/player_service.dart';
import '../theme.dart';
import '../models/models.dart';
import 'player_screen.dart';
import 'auth_screen.dart';

class ProfileScreen extends StatelessWidget {
  final PlayerService player; const ProfileScreen({super.key, required this.player});
  @override Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final u = app.currentUser;
    if (u == null) return const SizedBox.shrink();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile'), actions:[
        IconButton(icon: const Icon(Icons.logout), onPressed: (){ app.logout(); Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_)=>const AuthScreen()), (_)=>false); })
      ]),
      body: FutureBuilder<Map<String,int>>(future: app.myStats(), builder: (c,s){
        final stats = s.data ?? {};
        return ListView(padding: const EdgeInsets.all(16), children:[
          Row(children:[
            const CircleAvatar(radius: 34, backgroundColor: LXColors.surface2, child: Icon(Icons.person, size: 38, color: LXColors.muted)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
              Text(u.displayName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              Text('@${u.username} • ${u.isArtist ? "Artist" : "Listener"}', style: const TextStyle(color: LXColors.muted)),
              const SizedBox(height: 4),
              const Text('Owned-music only. LX Obsidian Labs.', style: TextStyle(color: LXColors.muted, fontSize: 12)),
            ]))
          ]),
          const SizedBox(height: 16),
          Row(children:[
            _Stat(label:'Tracks', value:'${stats['tracks'] ?? 0}'),
            _Stat(label:'Plays', value:'${stats['plays'] ?? 0}'),
            _Stat(label:'Followers', value:'${stats['followers'] ?? 0}'),
            _Stat(label:'Likes', value:'${stats['likes'] ?? 0}'),
          ]),
          const SizedBox(height: 16),
          Row(children:[
            Expanded(child: OutlinedButton.icon(onPressed: ()=>_createPlaylist(context, app), icon: const Icon(Icons.playlist_add), label: const Text('New playlist'))),
          ]),
          const SizedBox(height: 16),
          const Text('Your uploads', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 8),
          if (app.myTracks.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No uploads yet. Use Upload to publish owned music. Each upload is scanned and tagged to your artist profile.', style: TextStyle(color: LXColors.muted))))
          else ...app.myTracks.map((t)=>Card(child: ListTile(
            leading: const Icon(Icons.audiotrack_rounded, color: LXColors.electricBlue),
            title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${t.artistName} • ${t.status} • fp ${t.fingerprint.substring(0,10)}…', style: const TextStyle(color: LXColors.muted)),
            trailing: IconButton(icon: const Icon(Icons.play_arrow_rounded), onPressed: (){ player.playTrack(t, list: app.myTracks, at: app.myTracks.indexOf(t)); Navigator.of(context).push(MaterialPageRoute(builder: (_)=>ChangeNotifierProvider.value(value: player, child: PlayerScreen(track: t)))); }),
          ))),
          const SizedBox(height: 16),
          const Text('Playlists', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 8),
          FutureBuilder<List<Map<String,Object?>>>(future: app.playlists(), builder: (c,ps){
            final pls = ps.data ?? [];
            if (pls.isEmpty) return const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No playlists yet.', style: TextStyle(color: LXColors.muted))));
            return Column(children: pls.map((p)=>Card(child: ListTile(leading: const Icon(Icons.queue_music_rounded, color: LXColors.electricBlue), title: Text(p['name'] as String), subtitle: const Text('Playlist'), onTap: ()=>_openPlaylist(context, app, player, p['id'] as String, p['name'] as String)))).toList());
          }),
          const SizedBox(height: 24),
          const Center(child: Text('LX Music v0.1.0\nDeveloped and powered by LX Obsidian Labs.', textAlign: TextAlign.center, style: TextStyle(color: LXColors.muted, fontSize: 12))),
        ]);
      }),
    );
  }
}

class _Stat extends StatelessWidget { final String label; final String value; const _Stat({required this.label, required this.value});
  @override Widget build(BuildContext context){ return Expanded(child: Container(margin: const EdgeInsets.only(right:8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: LXColors.border)), child: Column(children:[Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)), const SizedBox(height:4), Text(label, style: const TextStyle(color: LXColors.muted, fontSize: 12))]))); }}

Future<void> _createPlaylist(BuildContext context, AppState app) async {
  final ctrl = TextEditingController();
  await showDialog(context: context, builder: (c)=>AlertDialog(backgroundColor: LXColors.surface, title: const Text('New playlist'), content: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'Playlist name')), actions:[TextButton(onPressed: ()=>Navigator.pop(c), child: const Text('Cancel')), ElevatedButton(onPressed: () async { if(ctrl.text.trim().isNotEmpty){ await app.createPlaylist(ctrl.text.trim()); } if(c.mounted) Navigator.pop(c); }, child: const Text('Create'))]));
}

Future<void> _openPlaylist(BuildContext context, AppState app, PlayerService player, String id, String name) async {
  final tracks = await app.playlistTracks(id);
  if (!context.mounted) return;
  Navigator.of(context).push(MaterialPageRoute(builder: (_)=>Scaffold(appBar: AppBar(title: Text(name)), body: tracks.isEmpty ? const Center(child: Text('No tracks in this playlist yet.', style: TextStyle(color: LXColors.muted))) : ListView.builder(itemCount: tracks.length, itemBuilder: (c,i){ final t=tracks[i]; return ListTile(leading: const Icon(Icons.music_note, color: LXColors.electricBlue), title: Text(t.title), subtitle: Text(t.artistName, style: const TextStyle(color: LXColors.muted)), onTap: (){ player.playTrack(t, list: tracks, at:i); }); }))));
}
""")
print('ok')
