import json, subprocess, urllib.request
token = subprocess.check_output(['gh','auth','token'], text=True).strip()
owner='lx-obsidian-labs'; repo='Lx-VRides'
body = '''## Summary
- Fix garbled passenger-facing status/copy in passenger home, fare quote, and driver offers screens.
- Make the passenger journey flow more functional: save the latest reviewed journey draft, restore it from Activity, swap pickup/destination, and block identical pickup/destination before review.
- Replace inert account tiles with honest "not connected yet" feedback instead of dead-end taps.

## Validation
- Not run: lutter analyze / lutter test (Flutter/Dart tooling is not installed in this workspace).
- Verified by source inspection: changed screens compile structurally in-place (imports/refs added for new draft state and swap action); no backend/API behavior changed.

## Risk / rollout
- Low-medium UI-only risk in passenger app flow; no schema/API/server changes.
- Roll back by reverting this branch/PR.
'''
data={
  'title':'Polish passenger journey review and offer flow',
  'head':'feat/passenger-journey-polish',
  'base':'main',
  'body':body,
  'draft':False
}
req=urllib.request.Request(f'https://api.github.com/repos/{owner}/{repo}/pulls', data=json.dumps(data).encode(), method='POST')
req.add_header('Authorization', f'Bearer {token}')
req.add_header('Accept','application/vnd.github+json')
req.add_header('X-GitHub-Api-Version','2022-11-28')
req.add_header('Content-Type','application/json')
try:
    with urllib.request.urlopen(req) as r:
        pr=json.loads(r.read())
        print(pr['html_url'])
        print(pr['number'])
        print(pr['state'])
except urllib.error.HTTPError as e:
    print('ERR', e.code, e.read().decode()[:800])
