import json, base64, subprocess, os, urllib.request

token = subprocess.check_output(['gh','auth','token'], text=True).strip()
owner='lx-obsidian-labs'; repo='Lx-VRides'; branch='feat/passenger-journey-polish'
base_commit='76681ed8b111770303f045c95aab1dfccc293e74'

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

# get base commit tree
commit = api('GET', f'https://api.github.com/repos/{owner}/{repo}/git/commits/{base_commit}')
base_tree = commit['tree']['sha']
print('base_tree', base_tree)

payload=json.load(open('payload.json'))
tree_entries=[]
for path,b64 in payload.items():
    # create blob
    blob = api('POST', f'https://api.github.com/repos/{owner}/{repo}/git/blobs', {'content':b64,'encoding':'base64'})
    tree_entries.append({'path':path,'mode':'100644','type':'blob','sha':blob['sha']})
    print('blob', path, blob['sha'])

new_tree = api('POST', f'https://api.github.com/repos/{owner}/{repo}/git/trees', {'base_tree':base_tree,'tree':tree_entries})
print('tree', new_tree['sha'])

new_commit = api('POST', f'https://api.github.com/repos/{owner}/{repo}/git/commits', {
    'message': "Polish passenger journey review and offer flow\n\n- Fix garbled pickup accuracy/status strings in passenger and quote screens\n- Save and restore the latest reviewed journey draft from Activity\n- Add pickup/destination swap and same-location validation before review\n- Replace non-functional account tiles with honest not-connected feedback",
    'tree': new_tree['sha'],
    'parents':[base_commit]
})
print('commit', new_commit['sha'])

ref = api('PATCH', f'https://api.github.com/repos/{owner}/{repo}/git/refs/heads/{branch}', {'sha':new_commit['sha'],'force':False})
print('ref', ref.get('ref'))
