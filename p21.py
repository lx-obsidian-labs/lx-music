names = ['cur_v_rides_theme.dart','cur_v_rides_nav_bar.dart','cur_live_ride_island.dart','cur_fare_quote_breakdown.dart','cur_fare_offer_composer.dart','cur_fare_quote.dart','cur_passenger_home_screen.dart','cur_driver_offers_screen.dart','cur_fare_quote_screen.dart']
out=[]
for name in names:
    try:
        t=open(name,encoding='utf-8').read().splitlines()
    except Exception as e:
        out.append((name,'ERR '+str(e),[]))
        continue
    out.append((name,len(t),t[:140]))
import json
open('inspect.json','w',encoding='utf-8').write(json.dumps(out))
print('ok')
