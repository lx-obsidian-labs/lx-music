import base64
b=open('pushed_fare_quote_screen.dart','rb').read()
old = b"                        : 'Current location \xc2\xb7 \xc2\xb1 m',"
print(old in b)
# try to locate by parts
print(b.find(b'Current location'))
print(b.find(b'accuracyMeters.round()} m'))
