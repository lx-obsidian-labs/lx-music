path='pushed_passenger_home_screen.dart'
t=open(path,encoding='utf-8').read()

old = """                  if (draft == null)
                    const Text(
                      'No recent journey yet. Plan a route and it will show up here for quick reference.',
                      style: TextStyle(color: VRideColors.muted, fontSize: 13, height: 1.5),
                    )
                  else ...[
                    _activityRow(Icons.my_location_rounded, VRideColors.cyanGlow, draft.pickup),
                    const SizedBox(height: 8),
                    _activityRow(Icons.location_on_rounded, VRideColors.electricBlue, draft.destination),
                    const SizedBox(height: 10),
                    Text(
                      draft.rideClass,
                      style: const TextStyle(
                        color: VRideColors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (draft.usedCurrentLocation) ...[
                      const SizedBox(height: 6),
                      const Text(
                        'Pickup used your current location.',
                        style: TextStyle(color: VRideColors.muted, fontSize: 11),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        OutlinedButton(
                          onPressed: () {
                            _pickup.text = draft.pickup;
                            _destination.text = draft.destination;
                            _selectedClass = draft.rideClass;
                            widget.viewModel.clearPickupLocation();
                            setState(() => _tab = 0);
                          },
                          child: const Text('Restore'),
                        ),
                        const SizedBox(width: 10),
                        FilledButton.tonal(
                          onPressed: _reviewRouteFromDraft,
                          child: const Text('Review again'),
                        ),
                      ],
                    ),
                  ],"""
new = """                  if (draft == null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: VRideColors.elevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: VRideColors.border),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.route_outlined, color: VRideColors.muted, size: 24),
                          SizedBox(height: 10),
                          Text(
                            'No recent journey yet',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Plan a route and it will show up here for quick reuse.',
                            style: TextStyle(color: VRideColors.muted, fontSize: 12, height: 1.5),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: VRideColors.elevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: VRideColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _activityRow(Icons.my_location_rounded, VRideColors.cyanGlow, draft.pickup),
                          const Padding(
                            padding: EdgeInsets.only(left: 7, top: 4, bottom: 4),
                            child: SizedBox(
                              height: 14,
                              child: VerticalDivider(color: VRideColors.border, thickness: 1.5),
                            ),
                          ),
                          _activityRow(Icons.location_on_rounded, VRideColors.electricBlue, draft.destination),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _chip(Icons.directions_car_outlined, draft.rideClass),
                              if (draft.usedCurrentLocation)
                                _chip(Icons.near_me_outlined, 'Current location'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            _pickup.text = draft.pickup;
                            _destination.text = draft.destination;
                            _selectedClass = draft.rideClass;
                            widget.viewModel.clearPickupLocation();
                            setState(() => _tab = 0);
                          },
                          icon: const Icon(Icons.edit_location_alt_outlined, size: 18),
                          label: const Text('Restore'),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: _reviewRouteFromDraft,
                          icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                          label: const Text('Review again'),
                        ),
                        TextButton(
                          onPressed: widget.viewModel.clearDraft,
                          child: const Text('Clear'),
                        ),
                      ],
                    ),
                  ],"""
if old not in t:
    print('NOT FOUND')
    raise SystemExit(1)
open('new_passenger_home_screen.dart','w',encoding='utf-8',newline='\n').write(t.replace(old,new))
print('ok')
