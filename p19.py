import json, subprocess, urllib.request
token = subprocess.check_output(['gh','auth','token'], text=True).strip()
owner='lx-obsidian-labs'; repo='Lx-VRides'
req=urllib.request.Request(f'https://api.github.com/repos/{owner}/{repo}/pulls/1')
req.add_header('Authorization', f'Bearer {token}')
req.add_header('Accept','application/vnd.github+json')
with urllib.request.urlopen(req) as r:
    d=json.loads(r.read())
    print(d['state'], d['html_url'])
    print(d['head']['sha'])
    print(d['title'])
