import '../models/area_unit.dart';
import '../models/calculation_results.dart';
import '../models/productivity_rating.dart';
import '../models/work_log_entry.dart';

/// Pure calculation engine covering core tractor productivity formulas.
class TractorCalculatorService {
  const TractorCalculatorService();

  /// Converts whole hours and additional minutes to decimal hours.
  double toDecimalHours({required double hours, double minutes = 0}) {
    return hours + (minutes / 60.0);
  }

  /// Function 1: Calculates area covered per hour and productivity rating.
  WorkRateResult calculateWorkRate({
    required double area,
    required double hoursWorked,
    required AreaUnit unit,
    String operation = 'Other',
    double? customBenchmarkAcresPerHour,
  }) {
    if (area <= 0) {
      throw ArgumentError.value(area, 'area', 'Area must be greater than zero.');
    }
    if (hoursWorked <= 0) {
      throw ArgumentError.value(
        hoursWorked,
        'hoursWorked',
        'Hours worked must be greater than zero.',
      );
    }

    final workRateSelected = area / hoursWorked;
    final areaInAcres = unit.convertTo(area, AreaUnit.acres);
    final acresPerHour = areaInAcres / hoursWorked;
    final hectaresPerHour =
        AreaUnit.acres.convertTo(acresPerHour, AreaUnit.hectares);

    final benchmark = customBenchmarkAcresPerHour ??
        TractorOperation.benchmarkFor(operation);

    final rating = ProductivityRating.fromRate(
      rateInAcresPerHour: acresPerHour,
      targetAcresPerHour: benchmark,
    );

    return WorkRateResult(
      area: area,
      unit: unit,
      hoursWorked: hoursWorked,
      workRateInSelectedUnit: workRateSelected,
      acresPerHour: acresPerHour,
      hectaresPerHour: hectaresPerHour,
      areaInAcres: areaInAcres,
      rating: rating,
      benchmarkAcresPerHour: benchmark,
    );
  }

  /// Function 2: Estimates time required to cover a remaining field area.
  TimeEstimateResult estimateTimeToComplete({
    required double remainingArea,
    required double workRate,
    required AreaUnit unit,
  }) {
    if (remainingArea <= 0) {
      throw ArgumentError.value(
        remainingArea,
        'remainingArea',
        'Remaining area must be greater than zero.',
      );
    }
    if (workRate <= 0) {
      throw ArgumentError.value(
        workRate,
        'workRate',
        'Work rate must be greater than zero.',
      );
    }

    final totalHours = remainingArea / workRate;
    final totalMinutes = (totalHours * 60).round();
    final wholeHours = totalMinutes ~/ 60;
    final remainingMinutes = totalMinutes % 60;

    return TimeEstimateResult(
      remainingArea: remainingArea,
      workRate: workRate,
      unit: unit,
      totalHours: totalHours,
      wholeHours: wholeHours,
      remainingMinutes: remainingMinutes,
      daysAtSixHours: totalHours / 6.0,
      daysAtEightHours: totalHours / 8.0,
    );
  }

  /// Function 3: Computes fuel efficiency and operating fuel cost.
  FuelCostResult calculateFuelAndCost({
    required double area,
    required double hoursWorked,
    required double fuelLiters,
    required double pricePerLiter,
    required AreaUnit unit,
  }) {
    if (area <= 0) {
      throw ArgumentError.value(area, 'area', 'Area must be greater than zero.');
    }
    if (hoursWorked <= 0) {
      throw ArgumentError.value(
        hoursWorked,
        'hoursWorked',
        'Hours worked must be greater than zero.',
      );
    }
    if (fuelLiters <= 0) {
      throw ArgumentError.value(
        fuelLiters,
        'fuelLiters',
        'Fuel used must be greater than zero.',
      );
    }
    if (pricePerLiter < 0) {
      throw ArgumentError.value(
        pricePerLiter,
        'pricePerLiter',
        'Fuel price cannot be negative.',
      );
    }

    final litersPerHour = fuelLiters / hoursWorked;
    final litersPerArea = fuelLiters / area;
    final totalCost = fuelLiters * pricePerLiter;
    final costPerHour = totalCost / hoursWorked;
    final costPerArea = totalCost / area;

    return FuelCostResult(
      unit: unit,
      litersPerHour: litersPerHour,
      litersPerArea: litersPerArea,
      totalCost: totalCost,
      costPerHour: costPerHour,
      costPerArea: costPerArea,
    );
  }

  /// Summarizes saved work log entries using normalized acre measurements.
  WorkLogSummary summarizeLogs(List<WorkLogEntry> entries) {
    if (entries.isEmpty) {
      return const WorkLogSummary(
        totalJobs: 0,
        totalAreaAcres: 0,
        totalHours: 0,
        averageAcresPerHour: 0,
      );
    }

    double totalArea = 0;
    double totalHours = 0;
    for (final entry in entries) {
      totalArea += entry.areaInAcres;
      totalHours += entry.hoursWorked;
    }

    final weightedAverage = totalHours > 0 ? totalArea / totalHours : 0.0;

    return WorkLogSummary(
      totalJobs: entries.length,
      totalAreaAcres: totalArea,
      totalHours: totalHours,
      averageAcresPerHour: weightedAverage,
    );
  }
}
