import '../models/area_unit.dart';

/// Function 4: Converts field area and work rate across all supported units.
class UnitConverterService {
  const UnitConverterService();

  /// Converts a single [value] from [from] unit to [to] unit.
  ///
  /// Because work rates share a constant time denominator (per hour),
  /// the exact same area factor applies to both area and rate conversion.
  double convert({
    required double value,
    required AreaUnit from,
    required AreaUnit to,
  }) {
    if (value < 0) {
      throw ArgumentError.value(value, 'value', 'Value cannot be negative.');
    }
    return from.convertTo(value, to);
  }

  /// Returns a map converting [value] from [from] into every [AreaUnit].
  Map<AreaUnit, double> convertToAll({
    required double value,
    required AreaUnit from,
  }) {
    if (value < 0) {
      throw ArgumentError.value(value, 'value', 'Value cannot be negative.');
    }
    return {
      for (final target in AreaUnit.values) target: from.convertTo(value, target),
    };
  }
}
