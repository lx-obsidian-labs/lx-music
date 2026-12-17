b=open('pushed_fare_quote_screen.dart','rb').read()
marker=b'Current location'
i=b.find(marker)
# replace from 'Current location' to " m',"
j=b.find(b" m',", i) + len(b" m',")
old=b[i:j]
new=b" \xc2\xb7 \xc2\xb1 m accuracy',"
print(old)
print(new)
out=b[:i]+new+b[j:]
open('new_fare_quote_screen.dart','wb').write(out)
print('ok')
