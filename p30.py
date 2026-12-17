import json, subprocess, urllib.request, base64
token = subprocess.check_output(['gh','auth','token'], text=True).strip()
owner='lx-obsidian-labs'; repo='Lx-VRides'; ref='feat/passenger-journey-polish'
paths=[
 'apps/passenger/lib/features/home/passenger_home_screen.dart',
 'apps/passenger/lib/features/home/passenger_home_view_model.dart',
 'apps/passenger/lib/features/quotes/fare_quote_screen.dart',
 'apps/passenger/lib/features/quotes/driver_offers_screen.dart',
]
for path in paths:
    url=f'https://api.github.com/repos/{owner}/{repo}/contents/{path}?ref={ref}'
    req=urllib.request.Request(url)
    req.add_header('Authorization', f'Bearer {token}')
    req.add_header('Accept','application/vnd.github+json')
    with urllib.request.urlopen(req) as r:
        d=json.loads(r.read())
        content=base64.b64decode(d['content'])
        name='pushed_'+path.split('/')[-1]
        open(name,'wb').write(content)
        # check for bad bytes
        bad = content.find(b'\xef\xbf\xbd')
        ell = content.find(b'\xe2\x80\xa6')
        print(name, 'fffd=', bad!=-1, 'ellipsis=', ell!=-1)
