class FareQuoteLineItem {
  const FareQuoteLineItem({
    required this.code,
    required this.label,
    required this.amountMinor,
  });

  final String code;
  final String label;
  final int amountMinor;

  factory FareQuoteLineItem.fromJson(Map<String, dynamic> json) =>
      FareQuoteLineItem(
        code: json['code'] as String,
        label: json['label'] as String,
        amountMinor: json['amountMinor'] as int,
      );
}

class FareQuote {
  const FareQuote({
    required this.quoteId,
    required this.currency,
    required this.totalMinor,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.tariffVersion,
    required this.expiresAt,
    required this.breakdown,
  });

  final String quoteId;
  final String currency;
  final int totalMinor;
  final int distanceMeters;
  final int durationSeconds;
  final String tariffVersion;
  final DateTime expiresAt;
  final List<FareQuoteLineItem> breakdown;

  factory FareQuote.fromJson(Map<String, dynamic> json) => FareQuote(
        quoteId: json['quoteId'] as String,
        currency: json['currency'] as String,
        totalMinor: json['totalMinor'] as int,
        distanceMeters: json['distanceMeters'] as int,
        durationSeconds: json['durationSeconds'] as int,
        tariffVersion: json['tariffVersion'] as String,
        expiresAt: DateTime.parse(json['expiresAt'] as String),
        breakdown: (json['breakdown'] as List<dynamic>)
            .map((item) => FareQuoteLineItem.fromJson(item as Map<String, dynamic>))
            .toList(growable: false),
      );
}

String formatMinorUnits(int amountMinor, String currency) {
  final sign = amountMinor < 0 ? '-' : '';
  final absolute = amountMinor.abs();
  final major = absolute ~/ 100;
  final minor = (absolute % 100).toString().padLeft(2, '0');
  return '$currency $sign$major.$minor';
}
