b=open('pushed_fare_quote_screen.dart','rb').read()
old=b"                        : 'Current location \xc2\xb7 \xc2\xb1 m',"
print(old in b)
# find actual
start=b.find(b"'Current location")
end=b.find(b"m',", start)+len(b"m',")
print(start,end)
print(b[start:end])
