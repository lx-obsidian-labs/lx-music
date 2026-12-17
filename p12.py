import base64,json
p=json.load(open('payload.json'))
# print shas we need - I know from earlier: passenger_home_screen 22007ce676404d9eb0e5f7e89fd2d6471b462f5e
# passenger_home_view_model 21fd223b5f5f343ddda0bcad3af1f012b1d79ee8
# fare_quote_screen af6d8bc951e138d2b74df8bde26e5b9739df8461
# driver_offers_screen cc0f13f3a91b0f7aacc7b0a8bc05dc72df191038
shas={
  'apps/passenger/lib/features/home/passenger_home_screen.dart':'22007ce676404d9eb0e5f7e89fd2d6471b462f5e',
  'apps/passenger/lib/features/home/passenger_home_view_model.dart':'21fd223b5f5f343ddda0bcad3af1f012b1d79ee8',
  'apps/passenger/lib/features/quotes/fare_quote_screen.dart':'af6d8bc951e138d2b74df8bde26e5b9739df8461',
  'apps/passenger/lib/features/quotes/driver_offers_screen.dart':'cc0f13f3a91b0f7aacc7b0a8bc05dc72df191038',
}
for k,v in shas.items():
    print(k, v)
