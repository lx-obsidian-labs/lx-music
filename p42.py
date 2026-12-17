# prepare commit payload
import json, base64
files = {
  'apps/passenger/lib/features/home/passenger_home_screen.dart': open('new_passenger_home_screen.dart','rb').read(),
  'apps/passenger/lib/features/home/passenger_home_view_model.dart': open('new_passenger_home_view_model.dart','rb').read(),
}
# verify bytes
for k,v in files.items():
    print(k, len(v), b'\xef\xbf\xbd' in v)
open('commit2.json','w').write(json.dumps({k:base64.b64encode(v).decode() for k,v in files.items()}))
