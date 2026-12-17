import json, subprocess, urllib.request
token = subprocess.check_output(['gh','auth','token'], text=True).strip()
owner='lx-obsidian-labs'; repo='Lx-VRides'
body = '''## Summary
- Fix garbled passenger-facing status/copy in passenger home, fare quote, and driver offers screens.
- Make the passenger journey flow more functional: save the latest reviewed journey draft, restore/review/clear it from Activity, swap pickup/destination, and block identical pickup/destination before review.
- Show pickup label plus current-location accuracy in journey review, and replace inert account tiles with honest "not connected yet" feedback.

## Validation
- Not run: lutter analyze / lutter test (Flutter/Dart tooling is not installed in this workspace).
- Verified by source inspection: changed Dart screens/view model references are consistent (draft state, swap/restore/clear actions, quote copy). No backend/API/schema changes.

## Risk / rollout
- Low-medium UI-only risk in passenger app flow.
- Roll back by reverting this PR.
'''
data={'body':body}
req=urllib.request.Request(f'https://api.github.com/repos/{owner}/{repo}/pulls/1', data=json.dumps(data).encode(), method='PATCH')
req.add_header('Authorization', f'Bearer {token}')
req.add_header('Accept','application/vnd.github+json')
req.add_header('X-GitHub-Api-Version','2022-11-28')
req.add_header('Content-Type','application/json')
with urllib.request.urlopen(req) as r:
    pr=json.loads(r.read())
    print(pr['html_url'])
    print(pr['head']['sha'])
