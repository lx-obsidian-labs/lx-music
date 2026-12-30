import os
base = r"C:\Users\KAIRO VILANE NATHAN\.openmausbot\workspaces\d4921155-834b-4c6c-84f2-9cde2081e311\apps\lx-music\lib\screens"
def w(name, s): open(os.path.join(base,name),'w',encoding='utf-8').write(s)

w('discover_screen.dart', r"""import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../services/player_service.dart';
import '../models/models.dart';
import '../theme.dart';
import 'player_screen.dart';

class DiscoverScreen extends StatefulWidget { final PlayerService player; const DiscoverScreen({super.key, required this.player}); @override State<DiscoverScreen> createState()=>_DiscoverScreenState(); }
class _DiscoverScreenState extends State<DiscoverScreen> {
  final q = TextEditingController();
  List<Track> results = [];
  bool searched = false;
  @override Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final source = searched ? results : app.feed;
    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: ListView(padding: const EdgeInsets.all(16), children:[
        TextField(controller: q, decoration: InputDecoration(hintText: 'Search tracks, artists, genres', prefixIcon: const Icon(Icons.search), suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward), onPressed: () async { final r = await app.search(q.text); setState(()=>{results=r,searched=true}); })), onSubmitted: (v) async { final r=await app.search(v); setState(()=>{results=r,searched=true}); }),
        const SizedBox(height: 16),
        const Text('Trending & latest', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        const SizedBox(height: 8),
        if (source.isEmpty) const Padding(padding: EdgeInsets.only(top:40), child: Center(child: Text('No tracks found. Upload original music to start the catalog.', style: TextStyle(color: LXColors.muted), textAlign: TextAlign.center)))
        else ...source.map((t)=>Card(child: ListTile(
          leading: Container(width:48,height:48, decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), gradient: const LinearGradient(colors:[Color(0xFF2E6BFF),Color(0xFF7A5CFF)])), child: const Icon(Icons.music_note,color: Colors.white)),
          title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('${t.artistName} • ${t.genre ?? 'Original'} • ${t.plays} plays', style: const TextStyle(color: LXColors.muted)),
          trailing: IconButton(icon: const Icon(Icons.play_circle_fill, color: LXColors.electricBlue), onPressed: (){ widget.player.playTrack(t, list: source, at: source.indexOf(t)); context.read<AppState>().recordPlay(t); Navigator.of(context).push(MaterialPageRoute(builder: (_)=>ChangeNotifierProvider.value(value: widget.player, child: PlayerScreen(track: t)))); }),
        ))),
      ]),
    );
  }
}
""")

w('upload_screen.dart', r"""import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';

class UploadScreen extends StatefulWidget { final VoidCallback onPublished; const UploadScreen({super.key, required this.onPublished}); @override State<UploadScreen> createState()=>_UploadScreenState(); }
class _UploadScreenState extends State<UploadScreen> {
  File? file; String? fileName;
  final title = TextEditingController();
  final artist = TextEditingController();
  final genre = TextEditingController();
  final desc = TextEditingController();
  final rights = TextEditingController();
  bool owns = false; bool busy=false; String? msg; bool ok=false;

  Future<void> pick() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['mp3','m4a','aac','wav','flac','ogg']);
    if (res!=null && res.files.single.path!=null) { setState(()=>{file=File(res.files.single.path!), fileName=res.files.single.name}); }
  }

  Future<void> submit() async {
    if (file==null) { setState(()=>msg='Select an audio file.'); return; }
    if (title.text.trim().isEmpty || artist.text.trim().isEmpty) { setState(()=>msg='Title and artist name are required.'); return; }
    if (!owns) { setState(()=>msg='You must confirm you own this music or have rights to distribute it.'); return; }
    setState(()=>{busy=true; msg=null; ok=false;});
    final err = await context.read<AppState>().uploadTrack(file: file!, title: title.text, artistName: artist.text, genre: genre.text, description: desc.text, ownershipDeclared: owns, rightsStatement: rights.text);
    setState(()=>busy=false);
    if (err!=null) { setState(()=>{msg=err; ok=false;}); }
    else { setState(()=>{msg='Upload scanned and published. It is now in your catalog/feed.'; ok=true; file=null; fileName=null; title.clear(); genre.clear(); desc.clear(); rights.clear(); owns=false;}); widget.onPublished(); }
  }

  @override Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;
    if (artist.text.isEmpty && user!=null) artist.text = user.displayName;
    return Scaffold(appBar: AppBar(title: const Text('Upload studio')), body: ListView(padding: const EdgeInsets.all(16), children:[
      const Text('Upload original music', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      const Text('Every upload is scanned (format/signature/hash fingerprint, duplicate check, ownership gate). Only owned/licensed music is allowed.', style: TextStyle(color: LXColors.muted)),
      const SizedBox(height: 16),
      OutlinedButton.icon(onPressed: pick, icon: const Icon(Icons.audio_file_outlined), label: Text(fileName ?? 'Select audio file (mp3/m4a/wav/flac/aac)')),
      const SizedBox(height: 12),
      TextField(controller: title, decoration: const InputDecoration(labelText: 'Song title *')),
      const SizedBox(height: 12),
      TextField(controller: artist, decoration: const InputDecoration(labelText: 'Artist name (tagged to your artist profile) *')),
      const SizedBox(height: 12),
      TextField(controller: genre, decoration: const InputDecoration(labelText: 'Genre')),
      const SizedBox(height: 12),
      TextField(controller: desc, decoration: const InputDecoration(labelText: 'Description'), maxLines: 2),
      const SizedBox(height: 12),
      TextField(controller: rights, decoration: const InputDecoration(labelText: 'Ownership/rights statement *', hintText: 'I own this recording/composition or have written permission to distribute it.')),
      const SizedBox(height: 8),
      CheckboxListTile(value: owns, onChanged: (v)=>setState(()=>owns=v??false), controlAffinity: ListTileControlAffinity.leading, contentPadding: EdgeInsets.zero,
        title: const Text('I confirm I own this music or hold the rights to distribute it. No copyrighted/infringing uploads.')),
      if (msg!=null) Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: (ok?LXColors.success: LXColors.danger).withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: Text(msg!, style: TextStyle(color: ok?LXColors.success: LXColors.danger))),
      const SizedBox(height: 12),
      ElevatedButton(onPressed: busy?null:submit, child: Text(busy?'Scanning & uploading…':'Scan & publish')),
      const SizedBox(height: 20),
      const Text('Scan includes: size/format/signature validation, SHA-256 fingerprint, duplicate-catalog check, ownership declaration gate, corruption/silence heuristic. External ACR/licensed fingerprint providers can be plugged in via backend.', style: TextStyle(color: LXColors.muted, fontSize: 12)),
    ]));
  }
}
""")

w('activity_screen.dart', r"""import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';

class ActivityScreen extends StatelessWidget { const ActivityScreen({super.key});
  @override Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Scaffold(appBar: AppBar(title: const Text('Activity')), body: FutureBuilder<List<Map<String,Object?>>>(
      future: app.notifications(),
      builder: (c,s){
        final items = s.data ?? [];
        if (items.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No activity yet. Uploads, scans, likes and follows will appear here.', textAlign: TextAlign.center, style: TextStyle(color: LXColors.muted))));
        return ListView.separated(itemCount: items.length, separatorBuilder: (_, __)=>const Divider(height:1), itemBuilder: (c,i){ final n=items[i]; return ListTile(leading: const Icon(Icons.bolt_rounded, color: LXColors.electricBlue), title: Text((n['message'] as String?) ?? ''), subtitle: Text((n['type'] as String?) ?? '', style: const TextStyle(color: LXColors.muted))); });
      }
    ));
  }
}
""")
print('ok')
