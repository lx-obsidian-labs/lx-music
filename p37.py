t=open('pushed_passenger_home_screen.dart',encoding='utf-8').read()
idx=t.find("if (draft == null)")
# print until the closing of that block
# find the matching end by counting
print(t[idx:idx+1400])
