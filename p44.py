path='pushed_fare_quote_screen.dart'
b=open(path,'rb').read()
old=b"                    pickupLocation == null\n                        ? pickup\n                        : 'Current location \xc2\xb7 \xc2\xb1 m',"
if old not in b:
    # try with the actual bytes
    idx=b.find(b'Current location')
    print(b[idx:idx+120])
    raise SystemExit(1)
new=b"                    pickupLocation == null\n                        ? pickup\n                        : ' \xc2\xb7 \xc2\xb1 m',"
open('new_fare_quote_screen.dart','wb').write(b.replace(old,new))
print('ok')
