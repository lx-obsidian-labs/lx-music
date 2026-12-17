import json, subprocess, urllib.request, base64
token = subprocess.check_output(['gh','auth','token'], text=True).strip()
owner='lx-obsidian-labs'; repo='Lx-VRides'; ref='feat/passenger-journey-polish'
paths=[
 'apps/passenger/lib/features/quotes/widgets/fare_quote_breakdown.dart',
 'apps/passenger/lib/features/quotes/fare_offer_composer.dart',
 'apps/passenger/lib/features/quotes/driver_offers_screen.dart',
 'apps/passenger/lib/features/quotes/fare_quote_screen.dart',
]
for path in paths:
    url=f'https://api.github.com/repos/{owner}/{repo}/contents/{path}?ref={ref}'
    req=urllib.request.Request(url)
    req.add_header('Authorization', f'Bearer {token}')
    req.add_header('Accept','application/vnd.github+json')
    with urllib.request.urlopen(req) as r:
        d=json.loads(r.read())
        content=base64.b64decode(d['content']).decode('utf-8',errors='replace')
        open('br_'+path.split('/')[-1],'w',encoding='utf-8',newline='\n').write(content)
        print('ok', path)
