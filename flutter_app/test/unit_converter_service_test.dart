import 'package:flutter_test/flutter_test.dart';
import 'package:tractor_work_rate_calculator/models/area_unit.dart';
import 'package:tractor_work_rate_calculator/services/unit_converter_service.dart';

void main() {
  const converter = UnitConverterService();

  group('Function 4 - UnitConverterService', () {
    test('converts 1 acre to expected equivalents', () {
      final map = converter.convertToAll(value: 1, from: AreaUnit.acres);

      expect(map[AreaUnit.acres], closeTo(1.0, 0.0001));
      expect(map[AreaUnit.hectares], closeTo(0.4047, 0.001));
      expect(map[AreaUnit.sqMeters], closeTo(4046.856, 0.01));
      expect(map[AreaUnit.cents], closeTo(100.0, 0.001));
      expect(map[AreaUnit.gunta], closeTo(40.0, 0.001));
    });

    test('converts hectares to acres accurately', () {
      final acres = converter.convert(
        value: 1,
        from: AreaUnit.hectares,
        to: AreaUnit.acres,
      );
      expect(acres, closeTo(2.471, 0.001));
    });

    test('throws ArgumentError on negative input', () {
      expect(
        () => converter.convert(
          value: -1,
          from: AreaUnit.acres,
          to: AreaUnit.hectares,
        ),
        throwsArgumentError,
      );
    });
  });
}
