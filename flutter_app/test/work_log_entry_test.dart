import 'package:flutter_test/flutter_test.dart';
import 'package:tractor_work_rate_calculator/models/area_unit.dart';
import 'package:tractor_work_rate_calculator/models/productivity_rating.dart';
import 'package:tractor_work_rate_calculator/models/work_log_entry.dart';

void main() {
  group('WorkLogEntry serialization', () {
    test('round-trips toJson and fromJson accurately', () {
      final original = WorkLogEntry(
        id: 'job-101',
        operation: 'Rotavator',
        area: 2.0,
        unit: AreaUnit.hectares,
        hoursWorked: 4.0,
        workRate: 0.5,
        areaInAcres: 4.9421,
        rateInAcresPerHour: 1.2355,
        rating: ProductivityRating.high,
        createdAt: DateTime(2026, 12, 24, 14, 30),
        notes: 'East paddy field',
      );

      final restored = WorkLogEntry.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.operation, original.operation);
      expect(restored.area, closeTo(original.area, 0.0001));
      expect(restored.unit, original.unit);
      expect(restored.hoursWorked, closeTo(original.hoursWorked, 0.0001));
      expect(restored.workRate, closeTo(original.workRate, 0.0001));
      expect(restored.rating, original.rating);
      expect(restored.notes, original.notes);
    });
  });

  group('ProductivityRating.fromRate', () {
    test('classifies ratings relative to target benchmark', () {
      expect(
        ProductivityRating.fromRate(rateInAcresPerHour: 0.5, targetAcresPerHour: 1.0),
        ProductivityRating.low,
      );
      expect(
        ProductivityRating.fromRate(rateInAcresPerHour: 1.0, targetAcresPerHour: 1.0),
        ProductivityRating.average,
      );
      expect(
        ProductivityRating.fromRate(rateInAcresPerHour: 1.2, targetAcresPerHour: 1.0),
        ProductivityRating.high,
      );
      expect(
        ProductivityRating.fromRate(rateInAcresPerHour: 1.5, targetAcresPerHour: 1.0),
        ProductivityRating.excellent,
      );
    });
  });
}
