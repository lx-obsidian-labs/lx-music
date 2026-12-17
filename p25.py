path='cur_fare_offer_composer.dart'
t=open(path,encoding='utf-8').read()
t=t.replace(" km �  min estimated",
            " km ·  min estimated")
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
    print('NOT FOUND')
else:
    t=t.replace(old,new)
    open(path,'w',encoding='utf-8',newline='\n').write(t)
    print('ok')
