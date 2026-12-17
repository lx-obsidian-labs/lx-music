import json, subprocess, urllib.request, base64
token = subprocess.check_output(['gh','auth','token'], text=True).strip()
owner='lx-obsidian-labs'; repo='Lx-VRides'; ref='feat/passenger-journey-polish'
paths=[
 'apps/driver/lib/features/home/driver_home_screen.dart',
 'apps/passenger/lib/features/quotes/driver_offers_screen.dart',
 'apps/passenger/lib/features/quotes/fare_quote_screen.dart',
 'apps/passenger/lib/features/home/ride_class_selector.dart',
 'packages/v_rides_design/lib/src/theme.dart',
 'apps/passenger/lib/features/home/passenger_home_screen.dart',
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
            print('ok', path, len(content))
    except Exception as e:
        print('err', path, e)
