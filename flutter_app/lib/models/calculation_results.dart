import 'area_unit.dart';
import 'productivity_rating.dart';

/// Output of Function 1: Work Rate Calculator.
class WorkRateResult {
  const WorkRateResult({
    required this.area,
    required this.unit,
    required this.hoursWorked,
    required this.workRateInSelectedUnit,
    required this.acresPerHour,
    required this.hectaresPerHour,
    required this.areaInAcres,
    required this.rating,
    required this.benchmarkAcresPerHour,
  });

  final double area;
  final AreaUnit unit;
  final double hoursWorked;
  final double workRateInSelectedUnit;
  final double acresPerHour;
  final double hectaresPerHour;
  final double areaInAcres;
  final ProductivityRating rating;
  final double benchmarkAcresPerHour;
}

/// Output of Function 2: Time-to-Complete Estimator.
class TimeEstimateResult {
  const TimeEstimateResult({
    required this.remainingArea,
    required this.workRate,
    required this.unit,
    required this.totalHours,
    required this.wholeHours,
    required this.remainingMinutes,
    required this.daysAtSixHours,
    required this.daysAtEightHours,
  });

  final double remainingArea;
  final double workRate;
  final AreaUnit unit;
  final double totalHours;
  final int wholeHours;
  final int remainingMinutes;
  final double daysAtSixHours;
  final double daysAtEightHours;

  String get formattedDuration => '${wholeHours}h ${remainingMinutes}m';
}

/// Output of Function 3: Fuel Efficiency & Cost Estimator.
class FuelCostResult {
  const FuelCostResult({
    required this.unit,
    required this.litersPerHour,
    required this.litersPerArea,
    required this.totalCost,
    required this.costPerHour,
    required this.costPerArea,
  });

  final AreaUnit unit;
  final double litersPerHour;
  final double litersPerArea;
  final double totalCost;
  final double costPerHour;
  final double costPerArea;
}

/// Summary statistics for Function 5: Work Log History.
class WorkLogSummary {
  const WorkLogSummary({
    required this.totalJobs,
    required this.totalAreaAcres,
    required this.totalHours,
    required this.averageAcresPerHour,
  });

  final int totalJobs;
  final double totalAreaAcres;
  final double totalHours;
  final double averageAcresPerHour;
}
