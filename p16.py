import json, subprocess, urllib.request, urllib.parse
token = subprocess.check_output(['gh','auth','token'], text=True).strip()
owner='lx-obsidian-labs'; repo='Lx-VRides'
q = urllib.parse.quote('repo:lx-obsidian-labs/Lx-VRides "Â"')
url=f'https://api.github.com/search/code?q={q}&per_page=20'
req=urllib.request.Request(url)
req.add_header('Authorization', f'Bearer {token}')
req.add_header('Accept','application/vnd.github.text-match+json')
req.add_header('X-GitHub-Api-Version','2022-11-28')
try:
    with urllib.request.urlopen(req) as r:
        d=json.loads(r.read())
        print('total', d.get('total_count'))
        for it in d.get('items',[]):
            print(it['path'])
            for m in it.get('text_matches',[]):
                frag=m.get('fragment','')
                print('  ', frag[:120].replace('\n',' '))
except urllib.error.HTTPError as e:
    print('ERR', e.code, e.read().decode()[:400])
