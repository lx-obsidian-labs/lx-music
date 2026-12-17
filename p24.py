path='cur_fare_quote_breakdown.dart'
t=open(path,encoding='utf-8').read()
t=t.replace("km  �   min estimated", "km ·  min estimated")
t=t.replace("Tariff  � Quote expires ",
            "Tariff  · Expires ")
open(path,'w',encoding='utf-8',newline='\n').write(t)
print('ok', '�' in t)
