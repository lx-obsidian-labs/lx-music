path = r"C:\Users\KAIRO VILANE NATHAN\.openmausbot\workspaces\d4921155-834b-4c6c-84f2-9cde2081e311\apps\lx-music\lib\screens\discover_screen.dart"
s = open(path,'r',encoding='utf-8').read()
old = "      appBar: AppBar(title: const Text('Discover')),"
new = """      appBar: AppBar(title: const Text('Discover'), actions:[IconButton(icon: const Icon(Icons.library_music_outlined), tooltip: 'Local library', onPressed: ()=>Navigator.of(context).push(MaterialPageRoute(builder: (_)=>ChangeNotifierProvider.value(value: widget.player, child: LibraryScreen(player: widget.player)))))]),"""
if old in s:
    s=s.replace(old,new)
    s=s.replace("import 'player_screen.dart';", "import 'player_screen.dart';\nimport 'library_screen.dart';")
    open(path,'w',encoding='utf-8').write(s)
    print('ok')
else:
    print('not found')
