path = r"C:\Users\KAIRO VILANE NATHAN\.openmausbot\workspaces\d4921155-834b-4c6c-84f2-9cde2081e311\apps\lx-music\lib\screens\player_screen.dart"
s = open(path,'r',encoding='utf-8').read()
old = "Text('Tagged artist profile: ${t.artistProfileId.substring(0,8)}… • ${t.status}', style: const TextStyle(color: LXColors.muted, fontSize: 12)),"
new = "Text('Tagged artist profile: ${(t.artistProfileId.length > 8 ? t.artistProfileId.substring(0,8) : t.artistProfileId)}… • ${t.status}', style: const TextStyle(color: LXColors.muted, fontSize: 12)),"
if old not in s:
    print('NOT FOUND')
else:
    open(path,'w',encoding='utf-8').write(s.replace(old,new))
    print('ok')
