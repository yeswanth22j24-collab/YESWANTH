import 'package:flutter/material.dart';

import '../models/area_unit.dart';
import '../models/calculation_results.dart';
import '../services/tractor_calculator_service.dart';
import '../theme/app_colors.dart';
import '../widgets/numeric_input_field.dart';
import '../widgets/result_metric_card.dart';
import '../widgets/unit_selector_chips.dart';

/// Function 2: Estimates hours and days required to finish a remaining field.
class TimeEstimatorScreen extends StatefulWidget {
  const TimeEstimatorScreen({
    super.key,
    required this.calculator,
    this.latestRateResult,
  });

  final TractorCalculatorService calculator;
  final WorkRateResult? latestRateResult;

  @override
  State<TimeEstimatorScreen> createState() => _TimeEstimatorScreenState();
}

class _TimeEstimatorScreenState extends State<TimeEstimatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _remainingAreaController = TextEditingController();
  final _workRateController = TextEditingController();

  AreaUnit _unit = AreaUnit.acres;
  TimeEstimateResult? _result;

  @override
  void dispose() {
    _remainingAreaController.dispose();
    _workRateController.dispose();
    super.dispose();
  }

  void _useLatestRate() {
    final latest = widget.latestRateResult;
    if (latest == null) return;
    setState(() {
      _unit = latest.unit;
      _workRateController.text =
          latest.workRateInSelectedUnit.toStringAsFixed(2);
    });
  }

  void _estimate() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final remainingArea = double.parse(_remainingAreaController.text.trim());
    final workRate = double.parse(_workRateController.text.trim());

    final result = widget.calculator.estimateTimeToComplete(
      remainingArea: remainingArea,
      workRate: workRate,
      unit: _unit,
    );

    setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) {
    final latest = widget.latestRateResult;
    final result = _result;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '2. Estimate Time to Finish',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Plan how long it will take to complete remaining fieldwork at your tractor speed.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  UnitSelectorChips(
                    selected: _unit,
                    onSelected: (unit) => setState(() => _unit = unit),
                  ),
                  const SizedBox(height: 14),
                  NumericInputField(
                    controller: _remainingAreaController,
                    label: 'Remaining Field Area',
                    hint: 'e.g. 12',
                    suffixText: _unit.shortLabel,
                    prefixIcon: Icons.crop_square_rounded,
                    validator: (value) {
                      final parsed = double.tryParse((value ?? '').trim());
                      if (parsed == null || parsed <= 0) {
                        return 'Enter remaining area greater than 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  NumericInputField(
                    controller: _workRateController,
                    label: 'Tractor Work Rate',
                    hint: 'e.g. 1.5',
                    suffixText: _unit.rateLabel,
                    prefixIcon: Icons.speed_rounded,
                    validator: (value) {
                      final parsed = double.tryParse((value ?? '').trim());
                      if (parsed == null || parsed <= 0) {
                        return 'Enter work rate greater than 0';
                      }
                      return null;
                    },
                  ),
                  if (latest != null) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _useLatestRate,
                      icon: const Icon(Icons.bolt_rounded, size: 18),
                      label: Text(
                        'Use latest rate: ${latest.workRateInSelectedUnit.toStringAsFixed(2)} ${latest.unit.rateLabel}',
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _estimate,
                    icon: const Icon(Icons.timer_rounded),
                    label: const Text('Estimate Time'),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (result != null) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Estimated Completion',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  ResultMetricCard(
                    title: 'Total Work Time Required',
                    value: result.formattedDuration,
                    subtitle:
                        '${result.totalHours.toStringAsFixed(2)} decimal hours for ${result.remainingArea.toStringAsFixed(2)} ${result.unit.shortLabel}',
                    icon: Icons.hourglass_bottom_rounded,
                    accentColor: AppColors.harvestAmber,
                    highlighted: true,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ResultMetricCard(
                          title: '6 hr / day shift',
                          value:
                              '${result.daysAtSixHours.toStringAsFixed(1)} days',
                          subtitle: 'Moderate schedule',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ResultMetricCard(
                          title: '8 hr / day shift',
                          value:
                              '${result.daysAtEightHours.toStringAsFixed(1)} days',
                          subtitle: 'Full workday',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
