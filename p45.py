# build commit: update 3 files on existing branch
import json, base64, subprocess, urllib.request

token = subprocess.check_output(['gh','auth','token'], text=True).strip()
owner='lx-obsidian-labs'; repo='Lx-VRides'; branch='feat/passenger-journey-polish'
parent='f781688f5aafe5336da4c5bde4c55b231cfdc75e' # current head

def api(method, url, data=None):
    req=urllib.request.Request(url, data=json.dumps(data).encode() if data else None, method=method)
    req.add_header('Authorization', f'Bearer {token}')
    req.add_header('Accept','application/vnd.github+json')
    req.add_header('X-GitHub-Api-Version','2022-11-28')
    if data: req.add_header('Content-Type','application/json')
    try:
        with urllib.request.urlopen(req) as r:
            return json.loads(r.read())
    except urllib.error.HTTPError as e:
        body=e.read().decode()
        print('ERR', e.code, body[:500])
        raise

commit = api('GET', f'https://api.github.com/repos/{owner}/{repo}/git/commits/{parent}')
base_tree = commit['tree']['sha']

files = {
  'apps/passenger/lib/features/home/passenger_home_screen.dart': open('new_passenger_home_screen.dart','rb').read(),
  'apps/passenger/lib/features/home/passenger_home_view_model.dart': open('new_passenger_home_view_model.dart','rb').read(),
  'apps/passenger/lib/features/quotes/fare_quote_screen.dart': open('new_fare_quote_screen.dart','rb').read(),
}
tree_entries=[]
for path,content in files.items():
    b64=base64.b64encode(content).decode()
    blob = api('POST', f'https://api.github.com/repos/{owner}/{repo}/git/blobs', {'content':b64,'encoding':'base64'})
    tree_entries.append({'path':path,'mode':'100644','type':'blob','sha':blob['sha']})
    print('blob', path)

new_tree = api('POST', f'https://api.github.com/repos/{owner}/{repo}/git/trees', {'base_tree':base_tree,'tree':tree_entries})
new_commit = api('POST', f'https://api.github.com/repos/{owner}/{repo}/git/commits', {
    'message': "Refine passenger activity UI and quote pickup context\n\n- Improve latest-journey card with clearer restore/review/clear actions\n- Add clearDraft to passenger home view model\n- Show pickup label alongside current-location accuracy in quote review",
    'tree': new_tree['sha'],
    'parents':[parent]
})
ref = api('PATCH', f'https://api.github.com/repos/{owner}/{repo}/git/refs/heads/{branch}', {'sha':new_commit['sha'],'force':False})
print('commit', new_commit['sha'])
print('ref', ref.get('ref'))
