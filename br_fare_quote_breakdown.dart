import 'package:material_ui/material_ui.dart';
import 'package:v_rides_design/v_rides_design.dart';

import '../models/fare_quote.dart';

class FareQuoteBreakdown extends StatelessWidget {
  const FareQuoteBreakdown({required this.quote, super.key});

  final FareQuote quote;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: VRideColors.surface,
        borderRadius: BorderRadius.circular(VRideRadii.card),
        border: Border.all(color: VRideColors.cyanGlow.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: VRideColors.electricBlue.withValues(alpha: 0.08),
            blurRadius: 20,
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'VERIFIED FARE ESTIMATE',
                style: TextStyle(
                  color: VRideColors.cyanGlow,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: VRideColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: VRideColors.success.withValues(alpha: 0.4)),
                ),
                child: const Text(
                  'SERVER QUOTE',
                  style: TextStyle(
                    color: VRideColors.success,
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            formatMinorUnits(quote.totalMinor, quote.currency),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: VRideColors.white,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.timer_outlined, color: VRideColors.cyanGlow, size: 14),
              const SizedBox(width: 5),
              Text(
                '${(quote.distanceMeters / 1000).toStringAsFixed(1)} km  ·  ${(quote.durationSeconds / 60).ceil()} min estimated',
                style: const TextStyle(color: VRideColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
          const Divider(height: 28, color: VRideColors.border),
          for (final item in quote.breakdown)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      item.label,
                      style: const TextStyle(color: VRideColors.muted, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    formatMinorUnits(item.amountMinor, quote.currency),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          const Divider(height: 20, color: VRideColors.border),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total Guaranteed',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
              Text(
                formatMinorUnits(quote.totalMinor, quote.currency),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                  color: VRideColors.cyanGlow,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Tariff ${quote.tariffVersion} · Quote expires ${quote.expiresAt.toLocal().toString().substring(0, 16)}',
            style: const TextStyle(color: VRideColors.muted, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
