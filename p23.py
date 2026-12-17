import json, subprocess, urllib.request, base64
token = subprocess.check_output(['gh','auth','token'], text=True).strip()
owner='lx-obsidian-labs'; repo='Lx-VRides'; ref='feat/passenger-journey-polish'
path='apps/passenger/lib/features/quotes/fare_quote_screen.dart'
url=f'https://api.github.com/repos/{owner}/{repo}/contents/{path}?ref={ref}'
req=urllib.request.Request(url)
req.add_header('Authorization', f'Bearer {token}')
req.add_header('Accept','application/vnd.github+json')
with urllib.request.urlopen(req) as r:
    d=json.loads(r.read())
    content=base64.b64decode(d['content'])
    # find the line
    for line in content.split(b'\n'):
        if b'Current location' in line:
            print(line)
            print(line.decode('utf-8',errors='replace'))
