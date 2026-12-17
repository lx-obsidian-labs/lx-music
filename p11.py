import json, base64
p=json.load(open('payload.json'))
# decode to text
for path,content in p.items():
    txt=base64.b64decode(content).decode('utf-8')
    open('tmp_'+path.split('/')[-1],'w',encoding='utf-8',newline='\n').write(txt)
print('ok')
