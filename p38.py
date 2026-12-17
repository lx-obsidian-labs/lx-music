t=open('pushed_passenger_home_screen.dart',encoding='utf-8').read()
lines=t.splitlines()
# show 372-520
for i in range(371, 520):
    if i < len(lines):
        print(f'{i+1:04d}:{lines[i]}')
