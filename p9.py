import base64, json
p=json.load(open('payload.json'))
# build upserts
upserts=[]
for path,content in p.items():
    upserts.append({"path":path,"content":content,"encoding":"base64"})
open('upserts.json','w').write(json.dumps(upserts))
print(len(upserts))
