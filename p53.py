b=open('pushed_fare_quote_screen.dart','rb').read()
# fix: replace the broken line
bad=b"                        : ' \xc2\xb7 \xc2\xb1 m accuracy',"
# wait - did I write that to pushed? no, I wrote to new_fare_quote_screen.dart
b2=open('new_fare_quote_screen.dart','rb').read()
print(bad in b2)
# show the area
i=b2.find(b'')
print(b2[i:i+120])
