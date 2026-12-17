import base64
b=open('pushed_fare_quote_screen.dart','rb').read()
old=b"                        : 'Current location \xc2\xb7 \xc2\xb1 m',"
new=b"                        : ' \xc2\xb7 \xc2\xb1 m accuracy',"
assert old in b
open('new_fare_quote_screen.dart','wb').write(b.replace(old,new))
print('ok')
