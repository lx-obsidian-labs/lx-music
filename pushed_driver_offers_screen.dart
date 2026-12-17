import 'package:material_ui/material_ui.dart';
import 'package:v_rides_core/v_rides_core.dart';
import 'package:v_rides_design/v_rides_design.dart';

class DriverOffersScreen extends StatefulWidget {
  const DriverOffersScreen({required this.offers, required this.onSelect, super.key});
  final List<DriverOffer> offers;
  final Future<void> Function(String offerId) onSelect;

  @override
  State<DriverOffersScreen> createState() => _DriverOffersScreenState();
}

class _DriverOffersScreenState extends State<DriverOffersScreen> {
  String? _selectingOfferId;

  Future<void> _select(String offerId) async {
    if (_selectingOfferId != null) return;
    setState(() => _selectingOfferId = offerId);
    try {
      await widget.onSelect(offerId);
    } finally {
      if (mounted) setState(() => _selectingOfferId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Driver offers')),
      body: SafeArea(
        child: widget.offers.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.hourglass_empty_rounded, color: VRideColors.cyanGlow, size: 42),
                      SizedBox(height: 16),
                      Text(
                        'Waiting for driver offers',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'When drivers respond to your fare, their verified offers will appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: VRideColors.muted, fontSize: 13, height: 1.5),
                      ),
                    ],
                  ),
                ),
              )
            : ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                children: [
                  Text(
                    'Choose your driver.',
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
                  const SizedBox(height: 6),
                  const Text(
                    'Compare the available offers. Your fare is locked when you select one.',
                    style: TextStyle(color: VRideColors.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  for (final offer in widget.offers) _offerCard(offer),
                ],
              ),
      ),
    );
  }

  Widget _offerCard(DriverOffer offer) {
    final isSelecting = _selectingOfferId == offer.offerId;
    final hasOtherSelection = _selectingOfferId != null && !isSelecting;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: VRideColors.surface,
        borderRadius: BorderRadius.circular(VRideRadii.card),
        border: Border.all(color: VRideColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: VRideColors.electricBlue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: VRideColors.cyanGlow.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.person_outline_rounded, color: VRideColors.cyanGlow, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      offer.vehicleLabel ?? 'Driver details pending',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    if (offer.driverRating != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            offer.driverRating!.toStringAsFixed(1),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ],
                    if (offer.estimatedPickupSeconds != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Estimated pickup ${(offer.estimatedPickupSeconds! / 60).ceil()} min',
                        style: const TextStyle(color: VRideColors.muted, fontSize: 11),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                formatRideMoney(offer.fareMinor, offer.currency),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: VRideColors.cyanGlow,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: hasOtherSelection || isSelecting ? null : () => _select(offer.offerId),
              child: Text(isSelecting ? 'Confirming driver…' : 'Select this driver'),
            ),
          ),
        ],
      ),
    );
  }
}
