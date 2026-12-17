import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:v_rides_design/v_rides_design.dart';
import 'package:v_rides_location/v_rides_location.dart';

import '../quotes/fare_quote_screen.dart';
import 'passenger_home_view_model.dart';

class PassengerHomeScreen extends StatefulWidget {
  const PassengerHomeScreen({super.key, this.locationRepository});

  final DeviceLocationRepository? locationRepository;

  @override
  State<PassengerHomeScreen> createState() => _PassengerHomeScreenState();
}

class _PassengerHomeScreenState extends State<PassengerHomeScreen> {
  int _currentTab = 0;
  final _formKey = GlobalKey<FormState>();
  final _pickup = TextEditingController();
  final _destination = TextEditingController();
  String _rideClass = 'Vride';
  late final PassengerHomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PassengerHomeViewModel(
      widget.locationRepository ?? const GeolocatorDeviceLocationRepository(),
    );
  }

  Future<void> _useCurrentLocation() async {
    await _viewModel.useCurrentLocation();
    if (!mounted) return;
    if (_viewModel.pickupLocation != null) {
      setState(() => _pickup.text = 'Current location');
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _pickup.dispose();
    _destination.dispose();
    super.dispose();
  }

  void _reviewRoute() {
    if (!_formKey.currentState!.validate()) return;
    final pickup = _pickup.text.trim();
    final destination = _destination.text.trim();
    if (pickup.toLowerCase() == destination.toLowerCase()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pickup and destination must be different.')),
      );
      return;
    }
    _viewModel.saveDraft(
      pickup: pickup,
      destination: destination,
      rideClass: _rideClass,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FareQuoteScreen(
          pickup: pickup,
          destination: destination,
          rideClass: _rideClass,
          pickupLocation: _viewModel.pickupLocation,
        ),
      ),
    );
  }

  void _reviewRouteFromDraft() {
    final draft = _viewModel.lastDraft;
    if (draft == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FareQuoteScreen(
          pickup: draft.pickup,
          destination: draft.destination,
          rideClass: draft.rideClass,
          pickupLocation: draft.usedCurrentLocation ? _viewModel.pickupLocation : null,
        ),
      ),
    );
  }

  void _swapLocations() {
    final pickupText = _pickup.text;
    _pickup.text = _destination.text;
    _destination.text = pickupText;
    _viewModel.clearPickupLocation();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _currentTab,
          children: [
            _buildBookTab(),
            _buildActivityTab(),
            _buildSafetyTab(),
            _buildAccountTab(),
          ],
        ),
      ),
      bottomNavigationBar: VRidesBottomNavBar(
        currentIndex: _currentTab,
        onTap: (index) => setState(() => _currentTab = index),
        items: const [
          VRidesNavItem(
            icon: Icons.explore_outlined,
            selectedIcon: Icons.explore_rounded,
            label: 'Book',
          ),
          VRidesNavItem(
            icon: Icons.route_outlined,
            selectedIcon: Icons.route_rounded,
            label: 'Activity',
          ),
          VRidesNavItem(
            icon: Icons.shield_outlined,
            selectedIcon: Icons.shield_rounded,
            label: 'Safety',
          ),
          VRidesNavItem(
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
            label: 'Account',
          ),
        ],
      ),
    );
  }

  Widget _buildBookTab() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 720;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, compact ? 8 : 14, 20, 10),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(),
                SizedBox(height: compact ? 8 : 14),
                const LiveRideIsland(role: RideIslandRole.passenger),
                SizedBox(height: compact ? 12 : 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Where to?',
                        style: TextStyle(
                          fontSize: compact ? 24 : 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.8,
                          color: VRideColors.white,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: VRideColors.electricBlue.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(VRideRadii.pill),
                        border: Border.all(color: VRideColors.cyanGlow.withValues(alpha: 0.3)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.bolt_rounded, color: VRideColors.cyanGlow, size: 12),
                          SizedBox(width: 4),
                          Text(
                            'LIVE DISPATCH',
                            style: TextStyle(
                              color: VRideColors.cyanGlow,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                const Text(
                  'Enter your journey details to review a fare.',
                  style: TextStyle(color: VRideColors.muted, fontSize: 12),
                ),
                SizedBox(height: compact ? 10 : 14),
                _locationField(
                  controller: _pickup,
                  icon: Icons.my_location_rounded,
                  iconColor: VRideColors.cyanGlow,
                  label: 'PICKUP',
                  hint: 'Enter pickup address or landmark',
                  onChanged: (_) => _viewModel.clearPickupLocation(),
                ),
                AnimatedBuilder(
                  animation: _viewModel,
                  builder: (context, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(left: 12, top: 2),
                        child: Text(
                          'Location is used only when you request it. Manual entry remains available.',
                          style: TextStyle(color: VRideColors.muted, fontSize: 9),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _viewModel.isLocating
                            ? null
                            : () {
                                _useCurrentLocation();
                              },
                        icon: _viewModel.isLocating
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: VRideColors.cyanGlow))
                            : const Icon(Icons.my_location_rounded,
                                size: 16, color: VRideColors.cyanGlow),
                        label: Text(
                          _viewModel.isLocating
                              ? 'Finding location…'
                              : 'Use current location',
                          style: const TextStyle(
                            color: VRideColors.cyanGlow,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      if (_viewModel.locationError != null) ...[
                        Padding(
                          padding: const EdgeInsets.only(left: 12, bottom: 2),
                          child: Text(
                            _viewModel.locationError!,
                            style: const TextStyle(
                                color: VRideColors.warning, fontSize: 10),
                          ),
                        ),
                        if (_viewModel.canOpenAppSettings)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () {
                                _viewModel.openAppSettings();
                              },
                              child: const Text('Open app settings'),
                            ),
                          ),
                        if (_viewModel.canOpenLocationSettings)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () {
                                _viewModel.openLocationSettings();
                              },
                              child: const Text('Open location settings'),
                            ),
                          ),
                      ],
                      if (_viewModel.pickupLocation != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 12, bottom: 4),
                          child: Text(
                            'Current location selected · accuracy  m',
                            style: const TextStyle(
                              color: VRideColors.success,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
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
                ),
                SizedBox(height: compact ? 12 : 16),
                const Text(
                  'CHOOSE YOUR RIDE',
                  style: TextStyle(
                    color: VRideColors.cyanGlow,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _rideOption('Vride', 'Everyday', Icons.directions_car_rounded),
                    const SizedBox(width: 8),
                    _rideOption('Comfort', 'Extra comfort',
                        Icons.airline_seat_recline_extra_rounded),
                    const SizedBox(width: 8),
                    _rideOption('XL', 'More space', Icons.airport_shuttle_rounded),
                  ],
                ),
                const Spacer(),
                const Text(
                  'Live location search and fare quotes are not connected yet. No price will be guessed.',
                  style: TextStyle(
                      color: VRideColors.muted, fontSize: 10, height: 1.4),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: _reviewRoute,
                  child: const Text('Review journey'),
                ),
                const SizedBox(height: 6),
                const Center(
                  child: Text(
                    'POWERED BY LX OBSIDIAN LABS',
                    style: TextStyle(
                      color: VRideColors.muted,
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActivityTab() {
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
              ),
          ],
        );
      },
    );
  }

  Widget _buildSafetyTab() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        _header(),
        const SizedBox(height: 20),
        Row(
          children: [
            const Icon(Icons.shield_rounded, color: VRideColors.cyanGlow, size: 28),
            const SizedBox(width: 10),
            Text(
              'Safety Suite',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.8,
                foreground: Paint()
                  ..shader = const LinearGradient(
                    colors: [VRideColors.white, VRideColors.cyanGlow],
                  ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Your protection is built into every step of the LX platform.',
          style: TextStyle(color: VRideColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 20),
        _safetyCard(
          icon: Icons.emergency_rounded,
          iconColor: Colors.redAccent,
          title: 'Emergency Assistance',
          description: 'Instantly connect with local emergency dispatch services with real-time GPS coords.',
        ),
        const SizedBox(height: 12),
        _safetyCard(
          icon: Icons.share_location_rounded,
          iconColor: VRideColors.cyanGlow,
          title: 'Share Trip Status',
          description: 'Send live journey tracking links to trusted family and friends.',
        ),
        const SizedBox(height: 12),
        _safetyCard(
          icon: Icons.verified_user_rounded,
          iconColor: VRideColors.success,
          title: 'Verified Driver Identity',
          description: 'Every driver undergoes strict background verification & biometric checks.',
        ),
      ],
    );
  }

  Widget _buildAccountTab() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        _header(),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                VRideColors.electricBlue.withValues(alpha: 0.25),
                VRideColors.surface,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(VRideRadii.card),
            border: Border.all(color: VRideColors.cyanGlow.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: VRideColors.electricBlue,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: VRideColors.electricBlue.withValues(alpha: 0.4),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: const Icon(Icons.person_rounded, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LX Platinum Member',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'passenger@lxobsidian.com',
                      style: TextStyle(color: VRideColors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'PREFERENCES',
          style: TextStyle(color: VRideColors.cyanGlow, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.4),
        ),
        const SizedBox(height: 12),
        _accountTile(Icons.payment_rounded, 'Payment Methods', 'Manage cards and digital wallets'),
        _accountTile(Icons.bookmark_border_rounded, 'Saved Places', 'Home, Work and frequent destinations'),
        _accountTile(Icons.notifications_none_rounded, 'Notifications', 'Manage ride alerts and promotions'),
        _accountTile(Icons.tune_rounded, 'App Settings', 'Theme, language and privacy controls'),
      ],
    );
  }

  Widget _header() => Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              gradient: VRideColors.primaryGradient,
              borderRadius: BorderRadius.circular(13),
              boxShadow: [
                BoxShadow(
                  color: VRideColors.electricBlue.withValues(alpha: 0.35),
                  blurRadius: 16,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LX V-RIDES',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    fontSize: 13,
                    color: VRideColors.white,
                  ),
                ),
                Text(
                  'PASSENGER',
                  style: TextStyle(
                    color: VRideColors.cyanGlow,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              backgroundColor: VRideColors.surface,
              showDragHandle: true,
              builder: (context) => const SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(22, 8, 22, 30),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Settings', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                      SizedBox(height: 16),
                      ListTile(leading: Icon(Icons.person_outline, color: VRideColors.cyanGlow), title: Text('Profile')),
                      ListTile(leading: Icon(Icons.shield_outlined, color: VRideColors.cyanGlow), title: Text('Safety and support')),
                      ListTile(leading: Icon(Icons.notifications_none, color: VRideColors.cyanGlow), title: Text('Notifications')),
                    ],
                  ),
                ),
              ),
            ),
            icon: const Icon(Icons.tune_rounded, color: VRideColors.muted),
          ),
        ],
      );

  Widget _locationField({
    required TextEditingController controller,
    required IconData icon,
    required Color iconColor,
    required String label,
    required String hint,
    ValueChanged<String>? onChanged,
  }) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
        decoration: BoxDecoration(
          color: VRideColors.surface,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: VRideColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: VRideColors.muted,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .8,
                    ),
                  ),
                  TextFormField(
                    controller: controller,
                    validator: (value) => (value == null || value.trim().isEmpty)
                        ? 'Enter a ${label.toLowerCase()} address'
                        : null,
                    decoration: InputDecoration(
                      hintText: hint,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      isDense: true,
                    ),
                    onChanged: onChanged,
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _rideOption(String name, String detail, IconData icon) {
    final selected = _rideClass == name;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: '$name, $detail',
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: () => setState(() => _rideClass = name),
          child: AnimatedContainer(
            duration: VRideMotion.quick,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
            decoration: BoxDecoration(
              color: selected ? const Color(0x292E6BFF) : VRideColors.surface,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                color: selected ? VRideColors.cyanGlow : VRideColors.border,
                width: selected ? 1.4 : 1,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: VRideColors.cyanGlow.withValues(alpha: 0.15),
                        blurRadius: 18,
                        spreadRadius: -7,
                      ),
                    ]
                  : const [],
            ),
            child: Column(
              children: [
                Icon(
                  icon,
                  color: selected ? VRideColors.cyanGlow : VRideColors.muted,
                  size: 21,
                ),
                const SizedBox(height: 6),
                Text(
                  name,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(color: VRideColors.muted, fontSize: 8),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _safetyCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: VRideColors.surface,
        borderRadius: BorderRadius.circular(VRideRadii.card),
        border: Border.all(color: VRideColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(color: VRideColors.muted, fontSize: 12, height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _activityRow(IconData icon, Color color, String text) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      );

  Widget _chip(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: VRideColors.surface,
          borderRadius: BorderRadius.circular(VRideRadii.pill),
          border: Border.all(color: VRideColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: VRideColors.cyanGlow),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );

  Widget _accountTile(IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: VRideColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VRideColors.border),
      ),
      child: ListTile(
        leading: Icon(icon, color: VRideColors.cyanGlow),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(color: VRideColors.muted, fontSize: 11)),
        trailing: const Icon(Icons.chevron_right_rounded, color: VRideColors.muted),
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(' is not connected yet.')),
        ),
      ),
    );
  }
}
