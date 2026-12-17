path='pushed_fare_quote_screen.dart'
t=open(path,encoding='utf-8').read()
old = """                  _routePoint(
                    Icons.my_location_rounded,
                    VRideColors.cyanGlow,
                    'PICKUP',
                    pickupLocation == null
                        ? pickup
                        : 'Current location \xc2\xb7 \xc2\xb1 m',
                  ),"""
new = """                  _routePoint(
                    Icons.my_location_rounded,
                    VRideColors.cyanGlow,
                    'PICKUP',
                    pickupLocation == null
                        ? pickup
                        : ' \xc2\xb7 \xc2\xb1 m',
                  ),"""
if old not in t:
    print('NOT FOUND')
    # debug
    idx=t.find('_routePoint')
    print(repr(t[idx:idx+300]))
    raise SystemExit(1)
open('new_fare_quote_screen.dart','w',encoding='utf-8',newline='\n').write(t.replace(old,new))
print('ok')
