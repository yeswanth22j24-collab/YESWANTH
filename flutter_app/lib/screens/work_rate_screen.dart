import 'package:flutter/material.dart';

import '../models/area_unit.dart';
import '../models/calculation_results.dart';
import '../models/work_log_entry.dart';
import '../services/tractor_calculator_service.dart';
import '../theme/app_colors.dart';
import '../widgets/numeric_input_field.dart';
import '../widgets/productivity_badge.dart';
import '../widgets/result_metric_card.dart';
import '../widgets/unit_selector_chips.dart';

/// Function 1: Calculates tractor work rate (area covered per hour) from manual inputs.
class WorkRateScreen extends StatefulWidget {
  const WorkRateScreen({
    super.key,
    required this.calculator,
    required this.onSaveLog,
    required this.onRateCalculated,
  });

  final TractorCalculatorService calculator;
  final Future<void> Function(WorkLogEntry entry) onSaveLog;
  final ValueChanged<WorkRateResult> onRateCalculated;

  @override
  State<WorkRateScreen> createState() => _WorkRateScreenState();
}

class _WorkRateScreenState extends State<WorkRateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _areaController = TextEditingController();
  final _hoursController = TextEditingController();
  final _minutesController = TextEditingController();
  final _notesController = TextEditingController();

  AreaUnit _unit = AreaUnit.acres;
  String _operation = TractorOperation.presets.first.name;
  WorkRateResult? _result;
  bool _savedCurrent = false;

  @override
  void dispose() {
    _areaController.dispose();
    _hoursController.dispose();
    _minutesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _calculate() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final area = double.parse(_areaController.text.trim());
    final hours = double.tryParse(_hoursController.text.trim()) ?? 0;
    final minutes = double.tryParse(_minutesController.text.trim()) ?? 0;
    final decimalHours =
        widget.calculator.toDecimalHours(hours: hours, minutes: minutes);

    if (decimalHours <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter hours or minutes greater than zero.'),
        ),
      );
      return;
    }

    final result = widget.calculator.calculateWorkRate(
      area: area,
      hoursWorked: decimalHours,
      unit: _unit,
      operation: _operation,
    );

    setState(() {
      _result = result;
      _savedCurrent = false;
    });
    widget.onRateCalculated(result);
  }

  Future<void> _saveToLog() async {
    final result = _result;
    if (result == null || _savedCurrent) return;

    final entry = WorkLogEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      operation: _operation,
      area: result.area,
      unit: result.unit,
      hoursWorked: result.hoursWorked,
      workRate: result.workRateInSelectedUnit,
      areaInAcres: result.areaInAcres,
      rateInAcresPerHour: result.acresPerHour,
      rating: result.rating,
      createdAt: DateTime.now(),
      notes: _notesController.text.trim(),
    );

    await widget.onSaveLog(entry);
    if (!mounted) return;
    setState(() => _savedCurrent = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Work session saved to Work Log.')),
    );
  }

  void _reset() {
    _areaController.clear();
    _hoursController.clear();
    _minutesController.clear();
    _notesController.clear();
    setState(() {
      _result = null;
      _savedCurrent = false;
    });
  }

  @override
  Widget build(BuildContext context) {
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
                    '1. Enter Completed Field Work',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _operation,
                    decoration: const InputDecoration(
                      labelText: 'Operation / Implement',
                      prefixIcon: Icon(Icons.agriculture_rounded),
                    ),
                    items: TractorOperation.presets
                        .map(
                          (op) => DropdownMenuItem(
                            value: op.name,
                            child: Text(
                              '${op.name} (ref: ${op.benchmarkAcresPerHour.toStringAsFixed(1)} ac/hr)',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _operation = value);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Area Unit',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  UnitSelectorChips(
                    selected: _unit,
                    onSelected: (unit) => setState(() => _unit = unit),
                  ),
                  const SizedBox(height: 14),
                  NumericInputField(
                    controller: _areaController,
                    label: 'Field Area Covered',
                    hint: 'e.g. 4.5',
                    suffixText: _unit.shortLabel,
                    prefixIcon: Icons.landscape_rounded,
                    validator: (value) {
                      final parsed = double.tryParse((value ?? '').trim());
                      if (parsed == null || parsed <= 0) {
                        return 'Enter a valid area greater than 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: NumericInputField(
                          controller: _hoursController,
                          label: 'Hours',
                          hint: 'e.g. 3',
                          suffixText: 'hr',
                          prefixIcon: Icons.schedule_rounded,
                          validator: (value) {
                            final text = (value ?? '').trim();
                            if (text.isEmpty) return null;
                            final parsed = double.tryParse(text);
                            if (parsed == null || parsed < 0) {
                              return 'Invalid';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: NumericInputField(
                          controller: _minutesController,
                          label: 'Minutes',
                          hint: '0 - 59',
                          suffixText: 'min',
                          allowDecimal: false,
                          validator: (value) {
                            final text = (value ?? '').trim();
                            if (text.isEmpty) return null;
                            final parsed = int.tryParse(text);
                            if (parsed == null || parsed < 0 || parsed >= 60) {
                              return '0 to 59';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      hintText: 'e.g. North plot, wet clay soil',
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                    maxLines: 1,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _calculate,
                          icon: const Icon(Icons.calculate_rounded),
                          label: const Text('Calculate Rate'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: _reset,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(76, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Clear'),
                      ),
                    ],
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
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Productivity Result',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      ProductivityBadge(rating: result.rating),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ResultMetricCard(
                    title: 'Calculated Work Rate',
                    value:
                        '${result.workRateInSelectedUnit.toStringAsFixed(2)} ${result.unit.rateLabel}',
                    subtitle:
                        '${result.area.toStringAsFixed(2)} ${result.unit.shortLabel} covered in ${result.hoursWorked.toStringAsFixed(2)} hrs',
                    icon: Icons.speed_rounded,
                    highlighted: true,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ResultMetricCard(
                          title: 'In Acres / hr',
                          value: '${result.acresPerHour.toStringAsFixed(2)} ac/hr',
                          subtitle:
                              'Benchmark: ${result.benchmarkAcresPerHour.toStringAsFixed(1)}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ResultMetricCard(
                          title: 'In Hectares / hr',
                          value:
                              '${result.hectaresPerHour.toStringAsFixed(2)} ha/hr',
                          subtitle: 'Standard metric',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    result.rating.description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _savedCurrent ? null : _saveToLog,
                      icon: Icon(
                        _savedCurrent
                            ? Icons.check_circle_rounded
                            : Icons.bookmark_add_rounded,
                      ),
                      label: Text(
                        _savedCurrent ? 'Saved to Work Log' : 'Save to Work Log',
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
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
