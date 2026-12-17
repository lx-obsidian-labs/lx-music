import base64
b=open('pushed_fare_quote_screen.dart','rb').read()
idx=b.find(b'Current location')
print(b[idx:idx+140])
