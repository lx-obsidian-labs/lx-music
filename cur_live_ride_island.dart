import 'package:material_ui/material_ui.dart';

import 'v_rides_theme.dart';

enum RideIslandRole { passenger, driver }

enum RideIslandStatus {
  idle,
  searching,
  matched,
  arriving,
  inProgress,
  completed,
}

/// Shared live-status surface for both sides of a ride.
/// Compact state is glanceable with cyan dynamic glows; tapping reveals rich role-specific context.
class LiveRideIsland extends StatefulWidget {
  const LiveRideIsland({
    required this.role,
    this.status = RideIslandStatus.idle,
    this.detail,
    super.key,
  });

  final RideIslandRole role;
  final RideIslandStatus status;
  final String? detail;

  @override
  State<LiveRideIsland> createState() => _LiveRideIslandState();
}

class _LiveRideIslandState extends State<LiveRideIsland> {
  bool _expanded = false;

  bool get _isActive => widget.status != RideIslandStatus.idle &&
      widget.status != RideIslandStatus.completed;

  String get _title => switch (widget.status) {
        RideIslandStatus.idle => 'Ready when you are',
        RideIslandStatus.searching => widget.role == RideIslandRole.driver
            ? 'Looking for nearby requests'
            : 'Finding your driver',
        RideIslandStatus.matched => widget.role == RideIslandRole.driver
            ? 'Passenger confirmed'
            : 'Your driver is confirmed',
        RideIslandStatus.arriving => widget.role == RideIslandRole.driver
            ? 'Navigate to pickup'
            : 'Driver is on the way',
        RideIslandStatus.inProgress => widget.role == RideIslandRole.driver
            ? 'Trip in progress'
            : 'You are on your way',
        RideIslandStatus.completed => 'Journey complete',
      };

  String get _eyebrow => switch (widget.status) {
        RideIslandStatus.idle => 'LX LIVE RIDE',
        RideIslandStatus.searching => 'SEARCHING',
        RideIslandStatus.matched => 'MATCHED',
        RideIslandStatus.arriving => 'PICKUP',
        RideIslandStatus.inProgress => 'ON THE ROAD',
        RideIslandStatus.completed => 'COMPLETED',
      };

  String get _description => widget.detail ??
      switch (widget.status) {
        RideIslandStatus.idle => widget.role == RideIslandRole.driver
            ? 'Your ride activity will appear here.'
            : 'Your driver and journey updates will appear here.',
        RideIslandStatus.searching =>
          'This status will update when the ride service is connected.',
        RideIslandStatus.matched =>
          'Your confirmed ride details will appear here.',
        RideIslandStatus.arriving =>
          'Pickup and arrival details will appear here.',
        RideIslandStatus.inProgress =>
          'Live route information will appear here.',
        RideIslandStatus.completed =>
          'Your completed journey details will appear here.',
      };

  IconData get _icon => switch (widget.status) {
        RideIslandStatus.idle => Icons.bolt_rounded,
        RideIslandStatus.searching => Icons.radar_rounded,
        RideIslandStatus.matched => Icons.person_pin_circle_outlined,
        RideIslandStatus.arriving => Icons.near_me_rounded,
        RideIslandStatus.inProgress => Icons.route_rounded,
        RideIslandStatus.completed => Icons.check_circle_outline_rounded,
      };

  Color get _statusColor => switch (widget.status) {
        RideIslandStatus.idle => VRideColors.muted,
        RideIslandStatus.searching => VRideColors.cyanGlow,
        RideIslandStatus.matched => VRideColors.success,
        RideIslandStatus.arriving => VRideColors.cyanGlow,
        RideIslandStatus.inProgress => VRideColors.success,
        RideIslandStatus.completed => VRideColors.success,
      };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      expanded: _expanded,
      label: 'Live ride status: $_title',
      child: AnimatedContainer(
        duration: VRideMotion.standard,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: VRideColors.glass,
          borderRadius: BorderRadius.circular(
            _expanded ? VRideRadii.card : VRideRadii.island,
          ),
          border: Border.all(
            color: _expanded
                ? VRideColors.cyanGlow.withValues(alpha: 0.4)
                : VRideColors.glassBorder,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
            if (_isActive || _expanded)
              BoxShadow(
                color: VRideColors.electricBlue.withValues(alpha: 0.15),
                blurRadius: 28,
                spreadRadius: -4,
              ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(_expanded ? VRideRadii.card : VRideRadii.island),
          child: InkWell(
            borderRadius: BorderRadius.circular(_expanded ? VRideRadii.card : VRideRadii.island),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AnimatedContainer(
                        duration: VRideMotion.standard,
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              VRideColors.electricBlue.withValues(alpha: 0.25),
                              VRideColors.cyanGlow.withValues(alpha: 0.12),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: VRideColors.cyanGlow.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Icon(
                          _icon,
                          color: VRideColors.cyanGlow,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  _eyebrow,
                                  style: const TextStyle(
                                    color: VRideColors.cyanGlow,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.4,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: _statusColor,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: _statusColor.withValues(alpha: 0.6),
                                        blurRadius: 8,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            AnimatedSwitcher(
                              duration: VRideMotion.quick,
                              child: Text(
                                _title,
                                key: ValueKey(_title),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: VRideColors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: VRideColors.elevated,
                          shape: BoxShape.circle,
                          border: Border.all(color: VRideColors.border),
                        ),
                        child: Icon(
                          _expanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: VRideColors.muted,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                  AnimatedSize(
                    duration: VRideMotion.standard,
                    curve: Curves.easeOutCubic,
                    child: _expanded
                        ? Padding(
                            padding: const EdgeInsets.only(
                              top: 14,
                              left: 2,
                              right: 2,
                            ),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.only(top: 12),
                              decoration: const BoxDecoration(
                                border: Border(
                                  top: BorderSide(color: VRideColors.border),
                                ),
                              ),
                              child: Text(
                                _description,
                                style: const TextStyle(
                                  color: VRideColors.textSecondary,
                                  fontSize: 13,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

