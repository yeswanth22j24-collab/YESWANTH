/// Classifies tractor productivity based on normalized work rate (acres/hour).
enum ProductivityRating {
  low(
    label: 'Low',
    description: 'Below target speed — check soil condition, gear, or implement width.',
  ),
  average(
    label: 'Average',
    description: 'Steady standard productivity for typical field conditions.',
  ),
  high(
    label: 'High',
    description: 'Strong field coverage rate with good operational efficiency.',
  ),
  excellent(
    label: 'Excellent',
    description: 'Peak machine productivity exceeding the benchmark rate.',
  );

  const ProductivityRating({
    required this.label,
    required this.description,
  });

  final String label;
  final String description;

  /// Rates productivity by comparing actual [rateInAcresPerHour] against a
  /// reference [targetAcresPerHour] (defaults to 1.0 ac/hr).
  static ProductivityRating fromRate({
    required double rateInAcresPerHour,
    double targetAcresPerHour = 1.0,
  }) {
    final safeTarget = targetAcresPerHour > 0 ? targetAcresPerHour : 1.0;
    final ratio = rateInAcresPerHour / safeTarget;
    if (ratio < 0.75) return ProductivityRating.low;
    if (ratio < 1.05) return ProductivityRating.average;
    if (ratio < 1.35) return ProductivityRating.high;
    return ProductivityRating.excellent;
  }
}
