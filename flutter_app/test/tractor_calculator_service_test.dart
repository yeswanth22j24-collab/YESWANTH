import 'package:flutter_test/flutter_test.dart';
import 'package:tractor_work_rate_calculator/models/area_unit.dart';
import 'package:tractor_work_rate_calculator/models/productivity_rating.dart';
import 'package:tractor_work_rate_calculator/models/work_log_entry.dart';
import 'package:tractor_work_rate_calculator/services/tractor_calculator_service.dart';

void main() {
  const service = TractorCalculatorService();

  group('Function 1 - calculateWorkRate', () {
    test('calculates acres per hour and hectares per hour accurately', () {
      final result = service.calculateWorkRate(
        area: 4.5,
        hoursWorked: 3.0,
        unit: AreaUnit.acres,
        operation: 'Plowing',
      );

      expect(result.workRateInSelectedUnit, closeTo(1.5, 0.0001));
      expect(result.acresPerHour, closeTo(1.5, 0.0001));
      expect(result.hectaresPerHour, closeTo(0.607, 0.001));
      expect(result.rating, ProductivityRating.excellent);
    });

    test('converts minutes correctly via toDecimalHours', () {
      expect(service.toDecimalHours(hours: 2, minutes: 30), closeTo(2.5, 0.0001));
      expect(service.toDecimalHours(hours: 1, minutes: 15), closeTo(1.25, 0.0001));
    });

    test('throws ArgumentError on zero area or hours', () {
      expect(
        () => service.calculateWorkRate(
          area: 0,
          hoursWorked: 2,
          unit: AreaUnit.acres,
        ),
        throwsArgumentError,
      );
      expect(
        () => service.calculateWorkRate(
          area: 4,
          hoursWorked: 0,
          unit: AreaUnit.acres,
        ),
        throwsArgumentError,
      );
    });
  });

  group('Function 2 - estimateTimeToComplete', () {
    test('estimates duration and shift days accurately', () {
      final result = service.estimateTimeToComplete(
        remainingArea: 12,
        workRate: 1.5,
        unit: AreaUnit.acres,
      );

      expect(result.totalHours, closeTo(8.0, 0.0001));
      expect(result.wholeHours, 8);
      expect(result.remainingMinutes, 0);
      expect(result.formattedDuration, '8h 0m');
      expect(result.daysAtSixHours, closeTo(1.333, 0.001));
      expect(result.daysAtEightHours, closeTo(1.0, 0.0001));
    });
  });

  group('Function 3 - calculateFuelAndCost', () {
    test('calculates fuel burn rate and cost metrics accurately', () {
      final result = service.calculateFuelAndCost(
        area: 5,
        hoursWorked: 4,
        fuelLiters: 18,
        pricePerLiter: 95,
        unit: AreaUnit.acres,
      );

      expect(result.litersPerHour, closeTo(4.5, 0.0001));
      expect(result.litersPerArea, closeTo(3.6, 0.0001));
      expect(result.totalCost, closeTo(1710.0, 0.0001));
      expect(result.costPerHour, closeTo(427.5, 0.0001));
      expect(result.costPerArea, closeTo(342.0, 0.0001));
    });
  });

  group('Function 5 - summarizeLogs', () {
    test('computes weighted average acres per hour across entries', () {
      final entries = [
        WorkLogEntry(
          id: '1',
          operation: 'Plowing',
          area: 3,
          unit: AreaUnit.acres,
          hoursWorked: 3,
          workRate: 1,
          areaInAcres: 3,
          rateInAcresPerHour: 1,
          rating: ProductivityRating.average,
          createdAt: DateTime(2026, 12, 24),
        ),
        WorkLogEntry(
          id: '2',
          operation: 'Harrowing',
          area: 6,
          unit: AreaUnit.acres,
          hoursWorked: 2,
          workRate: 3,
          areaInAcres: 6,
          rateInAcresPerHour: 3,
          rating: ProductivityRating.excellent,
          createdAt: DateTime(2026, 12, 24),
        ),
      ];

      final summary = service.summarizeLogs(entries);
      expect(summary.totalJobs, 2);
      expect(summary.totalAreaAcres, closeTo(9.0, 0.0001));
      expect(summary.totalHours, closeTo(5.0, 0.0001));
      expect(summary.averageAcresPerHour, closeTo(1.8, 0.0001));
    });
  });
}
