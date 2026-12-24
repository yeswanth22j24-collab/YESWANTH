/// Supported agricultural field area units with exact conversion factors to acres.
enum AreaUnit {
  acres(
    label: 'Acres',
    shortLabel: 'ac',
    rateLabel: 'ac/hr',
    sqMetersPerUnit: 4046.8564224,
  ),
  hectares(
    label: 'Hectares',
    shortLabel: 'ha',
    rateLabel: 'ha/hr',
    sqMetersPerUnit: 10000.0,
  ),
  sqMeters(
    label: 'Sq. Meters',
    shortLabel: 'm²',
    rateLabel: 'm²/hr',
    sqMetersPerUnit: 1.0,
  ),
  cents(
    label: 'Cents',
    shortLabel: 'cent',
    rateLabel: 'cent/hr',
    sqMetersPerUnit: 40.468564224,
  ),
  gunta(
    label: 'Gunta',
    shortLabel: 'gunta',
    rateLabel: 'gunta/hr',
    sqMetersPerUnit: 101.17141056,
  );

  const AreaUnit({
    required this.label,
    required this.shortLabel,
    required this.rateLabel,
    required this.sqMetersPerUnit,
  });

  final String label;
  final String shortLabel;
  final String rateLabel;
  final double sqMetersPerUnit;

  /// Converts a value from this unit to square meters.
  double toSqMeters(double value) => value * sqMetersPerUnit;

  /// Converts a value from this unit to [target].
  double convertTo(double value, AreaUnit target) {
    if (this == target) return value;
    final inSqMeters = toSqMeters(value);
    return inSqMeters / target.sqMetersPerUnit;
  }

  /// Parses an enum name safely, falling back to [AreaUnit.acres].
  static AreaUnit fromNameSafe(String? name) {
    for (final unit in AreaUnit.values) {
      if (unit.name == name) return unit;
    }
    return AreaUnit.acres;
  }
}
