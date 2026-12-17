import 'package:material_ui/material_ui.dart';
import 'package:v_rides_design/v_rides_design.dart';
import 'package:v_rides_core/v_rides_core.dart';
import 'package:v_rides_location/v_rides_location.dart';

import 'models/fare_quote.dart';
import 'fare_offer_composer.dart';
import 'widgets/fare_quote_breakdown.dart';

class FareQuoteScreen extends StatelessWidget {
  const FareQuoteScreen({
    required this.pickup,
    required this.destination,
    required this.rideClass,
    this.pickupLocation,
    this.quote,
    this.recommendation,
    this.onOfferSubmitted,
    super.key,
  });

  final String pickup;
  final String destination;
  final String rideClass;
  final DeviceLocation? pickupLocation;
  final FareQuote? quote;
  final FareRecommendation? recommendation;
  final Future<void> Function(int amountMinor)? onOfferSubmitted;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Journey review')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          children: [
            Text(
              'Your route',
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
            const SizedBox(height: 18),
            Container(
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
                children: [
                  _routePoint(
                    Icons.my_location_rounded,
                    VRideColors.cyanGlow,
                    'PICKUP',
                    pickupLocation == null
                        ? pickup
                        : 'Current location · ±${pickupLocation!.accuracyMeters.round()} m',
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 10, top: 4, bottom: 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        height: 24,
                        child: VerticalDivider(
                          color: VRideColors.cyanGlow,
                          thickness: 2,
                        ),
                      ),
                    ),
                  ),
                  _routePoint(
                    Icons.location_on_rounded,
                    VRideColors.electricBlue,
                    'DESTINATION',
                    destination,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: VRideColors.surface,
                borderRadius: BorderRadius.circular(VRideRadii.card),
                border: Border.all(color: VRideColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: VRideColors.electricBlue.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.directions_car_rounded,
                        color: VRideColors.cyanGlow, size: 20),
                  ),
                  const SizedBox(width: 14),
                  const Text(
                    'SELECTED RIDE',
                    style: TextStyle(
                      color: VRideColors.muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: VRideColors.elevated,
                      borderRadius: BorderRadius.circular(VRideRadii.pill),
                      border: Border.all(color: VRideColors.border),
                    ),
                    child: Text(
                      rideClass,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: VRideColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (quote == null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: VRideColors.surface,
                  borderRadius: BorderRadius.circular(VRideRadii.card),
                  border: Border.all(color: VRideColors.border),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FARE ESTIMATE',
                      style: TextStyle(
                        color: VRideColors.cyanGlow,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Not available',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: VRideColors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'A verified quote requires a mapped route and the active server tariff. We will show the full fare breakdown here before you can request a ride.',
                      style: TextStyle(
                        color: VRideColors.muted,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              )
            else
              FareQuoteBreakdown(quote: quote!),
            if (recommendation != null && onOfferSubmitted != null) ...[
              const SizedBox(height: 16),
              FareOfferComposer(
                recommendation: recommendation!,
                onSubmit: onOfferSubmitted!,
              ),
            ],
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: VRideColors.elevated.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: VRideColors.border),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: VRideColors.cyanGlow, size: 20),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'This is a journey review only. No booking has been created and no driver has been contacted.',
                      style: TextStyle(
                        color: VRideColors.muted,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _routePoint(
      IconData icon, Color iconColor, String label, String value) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: VRideColors.muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: VRideColors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}
