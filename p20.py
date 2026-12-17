import json, subprocess, urllib.request, base64
token = subprocess.check_output(['gh','auth','token'], text=True).strip()
owner='lx-obsidian-labs'; repo='Lx-VRides'; ref='main'
paths=[
 'packages/v_rides_design/lib/src/v_rides_theme.dart',
 'packages/v_rides_design/lib/src/live_ride_island.dart',
 'packages/v_rides_design/lib/src/v_rides_nav_bar.dart',
 'apps/passenger/lib/features/quotes/widgets/fare_quote_breakdown.dart',
 'apps/passenger/lib/features/quotes/fare_offer_composer.dart',
 'apps/passenger/lib/features/quotes/models/fare_quote.dart',
]
for path in paths:
    url=f'https://api.github.com/repos/{owner}/{repo}/contents/{path}?ref={ref}'
    req=urllib.request.Request(url)
    req.add_header('Authorization', f'Bearer {token}')
    req.add_header('Accept','application/vnd.github+json')
    try:
        with urllib.request.urlopen(req) as r:
            d=json.loads(r.read())
            content=base64.b64decode(d['content']).decode('utf-8',errors='replace')
            open('cur_'+path.split('/')[-1],'w',encoding='utf-8',newline='\n').write(content)
            print('ok', path)
    except Exception as e:
        print('err', path, e)
