import 'package:material_ui/material_ui.dart';
import 'package:v_rides_core/v_rides_core.dart';
import 'package:v_rides_design/v_rides_design.dart';

class FareOfferComposer extends StatefulWidget {
  const FareOfferComposer({required this.recommendation, required this.onSubmit, super.key});
  final FareRecommendation recommendation;
  final Future<void> Function(int amountMinor) onSubmit;

  @override
  State<FareOfferComposer> createState() => _FareOfferComposerState();
}

class _FareOfferComposerState extends State<FareOfferComposer> {
  late int _offerMinor;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _offerMinor = widget.recommendation.recommendedFareMinor;
  }

  @override
  void didUpdateWidget(covariant FareOfferComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recommendation.recommendationId != widget.recommendation.recommendationId) {
      _offerMinor = widget.recommendation.recommendedFareMinor;
    }
  }

  Future<void> _submit() async {
    if (_submitting || !widget.recommendation.acceptsOffer(_offerMinor)) return;
    setState(() => _submitting = true);
    try {
      await widget.onSubmit(_offerMinor);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final recommendation = widget.recommendation;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: VRideColors.surface,
        borderRadius: BorderRadius.circular(VRideRadii.card),
        border: Border.all(color: VRideColors.cyanGlow.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: VRideColors.electricBlue.withValues(alpha: 0.1),
            blurRadius: 24,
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
                'YOUR OFFER',
                style: TextStyle(
                  color: VRideColors.cyanGlow,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: VRideColors.electricBlue.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(VRideRadii.pill),
                  border: Border.all(color: VRideColors.cyanGlow.withValues(alpha: 0.3)),
                ),
                child: const Text(
                  'BIDDING ENABLED',
                  style: TextStyle(
                    color: VRideColors.cyanGlow,
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            formatRideMoney(_offerMinor, recommendation.currency),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: VRideColors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Recommended ${formatRideMoney(recommendation.recommendedFareMinor, recommendation.currency)}',
            style: const TextStyle(color: VRideColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Text(
            ' km ·  min estimated',
            style: const TextStyle(color: VRideColors.muted, fontSize: 11),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Min ',
                style: const TextStyle(color: VRideColors.muted, fontSize: 10),
              ),
              const Spacer(),
              Text(
                'Max ',
                style: const TextStyle(color: VRideColors.muted, fontSize: 10),
              ),
            ],
          ),
          if (recommendation.breakdown.isNotEmpty) ...[
            const SizedBox(height: 14),
            for (final item in recommendation.breakdown)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.label,
                        style: const TextStyle(color: VRideColors.muted, fontSize: 11),
                      ),
                    ),
                    Text(
                      formatRideMoney(item.amountMinor, recommendation.currency),
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 14),
          Slider(
            min: recommendation.minimumOfferMinor.toDouble(),
            max: recommendation.maximumOfferMinor.toDouble() == recommendation.minimumOfferMinor.toDouble()
                ? recommendation.minimumOfferMinor.toDouble() + 1
                : recommendation.maximumOfferMinor.toDouble(),
            value: _offerMinor.clamp(recommendation.minimumOfferMinor, recommendation.maximumOfferMinor).toDouble(),
            onChanged: _submitting || !recommendation.isValidRange
                ? null
                : (value) => setState(() {
                      _offerMinor = value.round().clamp(recommendation.minimumOfferMinor, recommendation.maximumOfferMinor);
                    }),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Min ${formatRideMoney(recommendation.minimumOfferMinor, recommendation.currency)}',
                style: const TextStyle(color: VRideColors.muted, fontSize: 10, fontWeight: FontWeight.w600),
              ),
              Text(
                'Max ${formatRideMoney(recommendation.maximumOfferMinor, recommendation.currency)}',
                style: const TextStyle(color: VRideColors.muted, fontSize: 10, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _submitting || !recommendation.isValidRange ? null : _submit,
            child: Text(_submitting ? 'Submitting offer…' : 'Send ride offer'),
          ),
          const SizedBox(height: 10),
          const Text(
            'Drivers may accept your offer or send a counteroffer. Your fare is only agreed when you select a driver.',
            style: TextStyle(color: VRideColors.muted, fontSize: 11, height: 1.45),
          ),
        ],
      ),
    );
  }
}
