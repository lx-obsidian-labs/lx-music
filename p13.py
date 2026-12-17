import json,base64
p=json.load(open('payload.json'))
upserts=[]
for path,content in p.items():
    # decode to plain text (these are dart source files)
    txt=base64.b64decode(content).decode('utf-8')
    upserts.append({"path":path,"content":txt,"encoding":"utf-8"})
payload={
  "owner":"lx-obsidian-labs",
  "repo":"Lx-VRides",
  "branch":"feat/passenger-journey-polish",
  "message":"Polish passenger journey review and offer flow\n\n- Fix garbled pickup accuracy/status strings in passenger and quote screens\n- Save and restore the latest reviewed journey draft from Activity\n- Add pickup/destination swap and same-location validation before review\n- Replace non-functional account tiles with honest not-connected feedback",
  "upserts":upserts
}
open('commit_utf8.json','w',encoding='utf-8').write(json.dumps(payload))
print('ok')
