import json
upserts=json.load(open('upserts.json'))
payload={
  "owner":"lx-obsidian-labs",
  "repo":"Lx-VRides",
  "branch":"feat/passenger-journey-polish",
  "message":"Polish passenger journey review and offer flow\n\n- Fix garbled pickup accuracy/status strings in passenger and quote screens\n- Save and restore the latest reviewed journey draft from Activity\n- Add pickup/destination swap and same-location validation before review\n- Replace non-functional account tiles with honest not-connected feedback",
  "upserts":upserts
}
open('commit.json','w').write(json.dumps(payload))
print('ok', len(json.dumps(payload)))
