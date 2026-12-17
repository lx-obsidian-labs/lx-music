import json, subprocess, urllib.request, base64
token = subprocess.check_output(['gh','auth','token'], text=True).strip()
owner='lx-obsidian-labs'; repo='Lx-VRides'; ref='main'
# list some dirs
def ls(path):
    url=f'https://api.github.com/repos/{owner}/{repo}/contents/{path}?ref={ref}'
    req=urllib.request.Request(url)
    req.add_header('Authorization', f'Bearer {token}')
    req.add_header('Accept','application/vnd.github+json')
    try:
        with urllib.request.urlopen(req) as r:
            d=json.loads(r.read())
            if isinstance(d,list):
                return [(x['type'],x['name']) for x in d]
            return d.get('name')
    except Exception as e:
        return str(e)
for p in ['packages/v_rides_design/lib/src','apps/passenger/lib/features/home','apps/driver/lib/features/home','apps/passenger/lib/features/quotes']:
    print('==',p)
    print(ls(p))
