path='passenger_home_screen.dart'
text=open(path,encoding='utf-8').read()
repls={
"                          'Finding location�?�'\n                              : 'Use current location',":"                          'Finding location...'\n                              : 'Use current location',",
"                            'Current location selected A� accuracy A�${_viewModel.pickupLocation!.accuracyMeters.round()} m',":"                            'Current location selected · accuracy ${_viewModel.pickupLocation!.accuracyMeters.round()} m',",
}
for k,v in repls.items():
    assert k in text, k[:50]
    text=text.replace(k,v)
open(path,'w',encoding='utf-8',newline='\n').write(text)
print('ok')
