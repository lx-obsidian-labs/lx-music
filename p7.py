import base64, json, pathlib
files = [
  ('passenger_home_screen.dart','apps/passenger/lib/features/home/passenger_home_screen.dart'),
  ('passenger_home_view_model.dart','apps/passenger/lib/features/home/passenger_home_view_model.dart'),
  ('fare_quote_screen.dart','apps/passenger/lib/features/quotes/fare_quote_screen.dart'),
  ('driver_offers_screen.dart','apps/passenger/lib/features/quotes/driver_offers_screen.dart'),
]
out = {}
for local, remote in files:
    b = pathlib.Path(local).read_bytes()
    out[remote] = base64.b64encode(b).decode()
pathlib.Path('payload.json').write_text(json.dumps(out))
print({k:len(v) for k,v in out.items()})
