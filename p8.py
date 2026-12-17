import base64,json
p=json.load(open('payload.json'))
for path,content in p.items():
    print('---')
    print(path)
    print(len(base64.b64decode(content)))
