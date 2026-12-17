path='driver_offers_screen.dart'
text=open(path,encoding='utf-8').read()
text=text.replace("Confirming driver�?�'","Confirming driver...'")
open(path,'w',encoding='utf-8',newline='\n').write(text)
print('ok')
