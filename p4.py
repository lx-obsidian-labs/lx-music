path='passenger_home_screen.dart'
text=open(path,encoding='utf-8').read()

old = """                const SizedBox(height: 4),
                _locationField(
                  controller: _destination,
                  icon: Icons.location_on_rounded,
                  iconColor: VRideColors.electricBlue,
                  label: 'DESTINATION',
                  hint: 'Where are you going?',
                ),"""
new = """                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Row(
                    children: [
                      const SizedBox(width: 32),
                      IconButton(
                        tooltip: 'Swap pickup and destination',
                        onPressed: _swapLocations,
                        icon: const Icon(Icons.swap_vert_rounded, color: VRideColors.muted, size: 20),
                        visualDensity: VisualDensity.compact,
                      ),
                      const Text(
                        'Swap',
                        style: TextStyle(color: VRideColors.muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                _locationField(
                  controller: _destination,
                  icon: Icons.location_on_rounded,
                  iconColor: VRideColors.electricBlue,
                  label: 'DESTINATION',
                  hint: 'Where are you going?',
                ),"""
if old not in text:
    print('NOT FOUND')
    raise SystemExit(1)
open(path,'w',encoding='utf-8',newline='\n').write(text.replace(old,new))
print('ok')
