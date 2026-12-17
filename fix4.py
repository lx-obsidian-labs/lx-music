path='fare_quote_screen.dart'
text=open(path,encoding='utf-8').read()
text=text.replace("Current location A� A� m'","Current location ·  m accuracy'")
open(path,'w',encoding='utf-8',newline='\n').write(text)
print('ok')
