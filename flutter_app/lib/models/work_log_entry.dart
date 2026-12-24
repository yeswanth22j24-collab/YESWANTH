import 'area_unit.dart';
import 'productivity_rating.dart';

/// Common tractor field operations with suggested benchmark work rates (ac/hr).
class TractorOperation {
  const TractorOperation({
    required this.name,
    required this.benchmarkAcresPerHour,
  });

  final String name;
  final double benchmarkAcresPerHour;

  static const List<TractorOperation> presets = [
    TractorOperation(name: 'Plowing', benchmarkAcresPerHour: 0.9),
    TractorOperation(name: 'Rotavator', benchmarkAcresPerHour: 1.1),
    TractorOperation(name: 'Harrowing', benchmarkAcresPerHour: 1.6),
    TractorOperation(name: 'Seeding', benchmarkAcresPerHour: 1.8),
    TractorOperation(name: 'Spraying', benchmarkAcresPerHour: 2.5),
    TractorOperation(name: 'Harvesting', benchmarkAcresPerHour: 1.3),
    TractorOperation(name: 'Other', benchmarkAcresPerHour: 1.0),
  ];

  static double benchmarkFor(String operationName) {
    for (final op in presets) {
      if (op.name == operationName) return op.benchmarkAcresPerHour;
    }
    return 1.0;
  }
}

/// Offline record of a completed tractor work session.
class WorkLogEntry {
  const WorkLogEntry({
    required this.id,
    required this.operation,
    required this.area,
    required this.unit,
    required this.hoursWorked,
    required this.workRate,
    required this.areaInAcres,
    required this.rateInAcresPerHour,
    required this.rating,
    required this.createdAt,
    this.notes = '',
  });

  final String id;
  final String operation;
  final double area;
  final AreaUnit unit;
  final double hoursWorked;
  final double workRate;
  final double areaInAcres;
  final double rateInAcresPerHour;
  final ProductivityRating rating;
  final DateTime createdAt;
  final String notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'operation': operation,
        'area': area,
        'unit': unit.name,
        'hoursWorked': hoursWorked,
        'workRate': workRate,
        'areaInAcres': areaInAcres,
        'rateInAcresPerHour': rateInAcresPerHour,
        'rating': rating.name,
        'createdAt': createdAt.toIso8601String(),
        'notes': notes,
      };

  factory WorkLogEntry.fromJson(Map<String, dynamic> json) {
    final ratingName = json['rating'] as String?;
    final parsedRating = ProductivityRating.values.firstWhere(
      (r) => r.name == ratingName,
      orElse: () => ProductivityRating.average,
    );

    return WorkLogEntry(
      id: (json['id'] as String?) ?? '',
      operation: (json['operation'] as String?) ?? 'Other',
      area: (json['area'] as num?)?.toDouble() ?? 0.0,
      unit: AreaUnit.fromNameSafe(json['unit'] as String?),
      hoursWorked: (json['hoursWorked'] as num?)?.toDouble() ?? 0.0,
      workRate: (json['workRate'] as num?)?.toDouble() ?? 0.0,
      areaInAcres: (json['areaInAcres'] as num?)?.toDouble() ?? 0.0,
      rateInAcresPerHour: (json['rateInAcresPerHour'] as num?)?.toDouble() ?? 0.0,
      rating: parsedRating,
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      notes: (json['notes'] as String?) ?? '',
    );
  }
}
