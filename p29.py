path='br_fare_offer_composer.dart'
t=open(path,encoding='utf-8').read()
old = """          const SizedBox(height: 14),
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
                'Min ',
                style: const TextStyle(color: VRideColors.muted, fontSize: 10, fontWeight: FontWeight.w600),
              ),
              Text(
                'Max ',
                style: const TextStyle(color: VRideColors.muted, fontSize: 10, fontWeight: FontWeight.w600),
              ),
            ],
          ),"""
new = """          const SizedBox(height: 14),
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
                'Min ',
                style: const TextStyle(color: VRideColors.muted, fontSize: 10, fontWeight: FontWeight.w600),
              ),
              Text(
                'Max ',
                style: const TextStyle(color: VRideColors.muted, fontSize: 10, fontWeight: FontWeight.w600),
              ),
            ],
          ),"""
if old not in t:
    print('NOT FOUND')
    # show context
    idx = t.find("Slider(")
    print(repr(t[idx:idx+200]))
else:
    print('FOUND')
