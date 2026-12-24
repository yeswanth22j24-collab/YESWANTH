import 'package:flutter/material.dart';

import '../models/area_unit.dart';
import '../models/calculation_results.dart';
import '../services/tractor_calculator_service.dart';
import '../theme/app_colors.dart';
import '../widgets/numeric_input_field.dart';
import '../widgets/result_metric_card.dart';
import '../widgets/unit_selector_chips.dart';

/// Function 3: Calculates tractor fuel consumption efficiency and fuel cost.
class FuelCostScreen extends StatefulWidget {
  const FuelCostScreen({
    super.key,
    required this.calculator,
  });

  final TractorCalculatorService calculator;

  @override
  State<FuelCostScreen> createState() => _FuelCostScreenState();
}

class _FuelCostScreenState extends State<FuelCostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _areaController = TextEditingController();
  final _hoursController = TextEditingController();
  final _fuelController = TextEditingController();
  final _priceController = TextEditingController(text: '95');

  AreaUnit _unit = AreaUnit.acres;
  FuelCostResult? _result;

  @override
  void dispose() {
    _areaController.dispose();
    _hoursController.dispose();
    _fuelController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _calculate() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final result = widget.calculator.calculateFuelAndCost(
      area: double.parse(_areaController.text.trim()),
      hoursWorked: double.parse(_hoursController.text.trim()),
      fuelLiters: double.parse(_fuelController.text.trim()),
      pricePerLiter: double.parse(_priceController.text.trim()),
      unit: _unit,
    );

    setState(() => _result = result);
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
                    '3. Fuel Efficiency & Cost',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Check diesel burn rate per hour, per field unit, and operating cost.',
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
                  Row(
                    children: [
                      Expanded(
                        child: NumericInputField(
                          controller: _areaController,
                          label: 'Area Covered',
                          hint: 'e.g. 5',
                          suffixText: _unit.shortLabel,
                          validator: (v) {
                            final p = double.tryParse((v ?? '').trim());
                            return (p == null || p <= 0) ? 'Required > 0' : null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: NumericInputField(
                          controller: _hoursController,
                          label: 'Hours Worked',
                          hint: 'e.g. 4',
                          suffixText: 'hr',
                          validator: (v) {
                            final p = double.tryParse((v ?? '').trim());
                            return (p == null || p <= 0) ? 'Required > 0' : null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: NumericInputField(
                          controller: _fuelController,
                          label: 'Fuel Used',
                          hint: 'e.g. 18',
                          suffixText: 'L',
                          prefixIcon: Icons.local_gas_station_rounded,
                          validator: (v) {
                            final p = double.tryParse((v ?? '').trim());
                            return (p == null || p <= 0) ? 'Required > 0' : null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: NumericInputField(
                          controller: _priceController,
                          label: 'Fuel Price / L',
                          hint: 'e.g. 95',
                          suffixText: '₹/L',
                          validator: (v) {
                            final p = double.tryParse((v ?? '').trim());
                            return (p == null || p < 0) ? 'Invalid' : null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _calculate,
                    icon: const Icon(Icons.local_gas_station_rounded),
                    label: const Text('Calculate Fuel & Cost'),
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
                    'Fuel & Cost Summary',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  ResultMetricCard(
                    title: 'Total Fuel Cost',
                    value: '₹${result.totalCost.toStringAsFixed(2)}',
                    icon: Icons.currency_rupee_rounded,
                    accentColor: AppColors.harvestAmber,
                    highlighted: true,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ResultMetricCard(
                          title: 'Fuel / Hour',
                          value: '${result.litersPerHour.toStringAsFixed(2)} L/hr',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ResultMetricCard(
                          title: 'Fuel / ${result.unit.shortLabel}',
                          value:
                              '${result.litersPerArea.toStringAsFixed(2)} L/${result.unit.shortLabel}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ResultMetricCard(
                          title: 'Cost / Hour',
                          value: '₹${result.costPerHour.toStringAsFixed(2)}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ResultMetricCard(
                          title: 'Cost / ${result.unit.shortLabel}',
                          value: '₹${result.costPerArea.toStringAsFixed(2)}',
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
