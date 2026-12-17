path='new_passenger_home_screen.dart'
t=open(path,encoding='utf-8').read()
old = """            if (draft == null)
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: VRideColors.surface,
                  borderRadius: BorderRadius.circular(VRideRadii.card),
                  border: Border.all(color: VRideColors.border),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.history_toggle_off_rounded, color: VRideColors.cyanGlow, size: 36),
                    SizedBox(height: 14),
                    Text(
                      'No recent trips recorded',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Your journey quotes, driver bids and trip receipts will appear here once connected.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: VRideColors.muted, fontSize: 12, height: 1.5),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: VRideColors.surface,
                  borderRadius: BorderRadius.circular(VRideRadii.card),
                  border: Border.all(color: VRideColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: VRideColors.electricBlue.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.receipt_long_rounded, color: VRideColors.cyanGlow),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Latest journey review',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: VRideColors.elevated,
                            borderRadius: BorderRadius.circular(VRideRadii.pill),
                            border: Border.all(color: VRideColors.border),
                          ),
                          child: Text(
                            draft.rideClass,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _activityRow(Icons.my_location_rounded, VRideColors.cyanGlow, draft.pickup),
                    const SizedBox(height: 8),
                    _activityRow(Icons.location_on_rounded, VRideColors.electricBlue, draft.destination),
                    const SizedBox(height: 12),
                    Text(
                      draft.usedCurrentLocation
                          ? 'Pickup used a one-time current location fix.'
                          : 'Pickup was entered manually.',
                      style: const TextStyle(color: VRideColors.muted, fontSize: 11),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              _pickup.text = draft.pickup;
                              _destination.text = draft.destination;
                              setState(() => _rideClass = draft.rideClass);
                              _currentTab = 0;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Journey draft restored.')),
                              );
                            },
                            child: const Text('Restore draft'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: _reviewRouteFromDraft,
                            child: const Text('Review again'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),"""
new = """            if (draft == null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: VRideColors.surface,
                  borderRadius: BorderRadius.circular(VRideRadii.card),
                  border: Border.all(color: VRideColors.border),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.route_outlined, color: VRideColors.cyanGlow, size: 32),
                    SizedBox(height: 14),
                    Text(
                      'No recent journey yet',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Review a route and it will show up here so you can restore or review it again.',
                      style: TextStyle(color: VRideColors.muted, fontSize: 12, height: 1.5),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: VRideColors.surface,
                  borderRadius: BorderRadius.circular(VRideRadii.card),
                  border: Border.all(color: VRideColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: VRideColors.electricBlue.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.receipt_long_rounded, color: VRideColors.cyanGlow),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Latest journey review',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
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
                              _chip(
                                Icons.near_me_outlined,
                                draft.usedCurrentLocation ? 'Current location' : 'Manual pickup',
                              ),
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
                            setState(() => _rideClass = draft.rideClass);
                            _currentTab = 0;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Journey draft restored.')),
                            );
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
                          onPressed: () {
                            _viewModel.clearDraft();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Recent journey cleared.')),
                            );
                          },
                          child: const Text('Clear'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),"""
if old not in t:
    print('NOT FOUND')
    raise SystemExit(1)
open('new_passenger_home_screen.dart','w',encoding='utf-8',newline='\n').write(t.replace(old,new))
print('ok')
