import json
d=json.load(open('inspect.json',encoding='utf-8'))
# show specific files
want={'cur_v_rides_theme.dart','cur_fare_quote_breakdown.dart','cur_fare_offer_composer.dart','cur_v_rides_nav_bar.dart','cur_live_ride_island.dart','cur_driver_offers_screen.dart','cur_fare_quote_screen.dart'}
for name,n,lines in d:
    if name in want:
        print('\n=====FILE',name,'=====')
        for i,l in enumerate(lines,1):
            print(f'{i:03d}:{l}')
