path='cur_fare_offer_composer.dart'
t=open(path,encoding='utf-8').read()
# replace the garbled distance line
import re
t2=re.sub(r"\$\{\(recommendation\.distanceMeters / 1000\)\.toStringAsFixed\(1\)\} km .*? \$\{\(recommendation\.durationSeconds / 60\)\.ceil\(\)\} min estimated",
          " km ·  min estimated", t)
if t2==t:
    print('NOT FOUND')
    # debug
    for line in t.splitlines():
        if 'km' in line and 'min estimated' in line:
            print(repr(line))
else:
    t=t2
    old='''          const SizedBox(height: 14),
          Text(
            ' km ·  min estimated',
            style: const TextStyle(color: VRideColors.muted, fontSize: 11),
          ),'''
    new='''          const SizedBox(height: 14),
          Text(
            ' km ·  min estimated',
            style: const TextStyle(color: VRideColors.muted, fontSize: 11),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Min ',
                style: const TextStyle(color: VRideColors.muted, fontSize: 10),
              ),
              const Spacer(),
              Text(
                'Max ',
                style: const TextStyle(color: VRideColors.muted, fontSize: 10),
              ),
            ],
          ),'''
    if old not in t:
        print('NO BLOCK')
    else:
        t=t.replace(old,new)
    open(path,'w',encoding='utf-8',newline='\n').write(t)
    print('ok')
