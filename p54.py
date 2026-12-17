b=open('pushed_fare_quote_screen.dart','rb').read()
old=b"                        : 'Current location \xc2\xb7 \xc2\xb1 m',"
new=b"                        : ' \xc2\xb7 \xc2\xb1 m accuracy',"
if old not in b:
    # try to find
    i=b.find(b'Current location')
    j=b.find(b" m',", i) + len(b" m',")
    print('using slice', b[i:j])
    b2=b[:i] + b" \xc2\xb7 \xc2\xb1 m accuracy'," + b[j:]
else:
    b2=b.replace(old,new)
open('new_fare_quote_screen.dart','wb').write(b2)
print('ok')
print(b"" in b2)
