import base64
b=open('pushed_fare_quote_screen.dart','rb').read()
old=b"                    pickupLocation == null\n                        ? pickup\n                        : 'Current location \xc2\xb7 \xc2\xb1 m',"
new=b"                    pickupLocation == null\n                        ? pickup\n                        : ' \xc2\xb7 \xc2\xb1 m accuracy',"
assert old in b, 'not found'
open('new_fare_quote_screen.dart','wb').write(b.replace(old,new))
print('ok')
