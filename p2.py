path='passenger_home_screen.dart'
text=open(path,encoding='utf-8').read()

old = """  Widget _buildActivityTab() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        _header(),
        const SizedBox(height: 20),
        const Text(
          'Your Journeys',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -0.8),
        ),
        const SizedBox(height: 6),
        const Text(
          'Track active rides and past fare quotes.',
          style: TextStyle(color: VRideColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 20),
        const LiveRideIsland(role: RideIslandRole.passenger),
        const SizedBox(height: 24),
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
        ),
      ],
    );
  }"""

new = """  Widget _buildActivityTab() {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        final draft = _viewModel.lastDraft;
        return ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            _header(),
            const SizedBox(height: 20),
            const Text(
              'Your Journeys',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -0.8),
            ),
            const SizedBox(height: 6),
            const Text(
              'Track active rides and past fare quotes.',
              style: TextStyle(color: VRideColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 20),
            const LiveRideIsland(role: RideIslandRole.passenger),
            const SizedBox(height: 24),
            if (draft == null)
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
              ),
          ],
        );
      },
    );
  }"""
assert old in text
open(path,'w',encoding='utf-8',newline='\n').write(text.replace(old,new))
print('ok')
