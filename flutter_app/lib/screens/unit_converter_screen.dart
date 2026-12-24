import 'package:flutter/material.dart';

import '../models/area_unit.dart';
import '../services/unit_converter_service.dart';
import '../theme/app_colors.dart';
import '../widgets/numeric_input_field.dart';
import '../widgets/unit_selector_chips.dart';

/// Function 4: Converts field area or work rate across all agricultural units.
class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({
    super.key,
    required this.converter,
  });

  final UnitConverterService converter;

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  final _valueController = TextEditingController(text: '1');
  AreaUnit _fromUnit = AreaUnit.acres;
  bool _rateMode = false;

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  String _formatValue(double value) {
    if (value >= 1000) return value.toStringAsFixed(1);
    if (value >= 10) return value.toStringAsFixed(2);
    if (value >= 1) return value.toStringAsFixed(3);
    return value.toStringAsFixed(4);
  }

  @override
  Widget build(BuildContext context) {
    final parsed = double.tryParse(_valueController.text.trim());
    final validValue = (parsed != null && parsed >= 0) ? parsed : 0.0;
    final conversions = widget.converter.convertToAll(
      value: validValue,
      from: _fromUnit,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '4. Area & Work Rate Converter',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      label: Text('Area'),
                      icon: Icon(Icons.crop_free_rounded),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('Work Rate'),
                      icon: Icon(Icons.speed_rounded),
                    ),
                  ],
                  selected: {_rateMode},
                  onSelectionChanged: (selection) {
                    setState(() => _rateMode = selection.first);
                  },
                ),
                const SizedBox(height: 14),
                NumericInputField(
                  controller: _valueController,
                  label: _rateMode ? 'Work Rate Value' : 'Field Area Value',
                  hint: 'e.g. 2.5',
                  suffixText:
                      _rateMode ? _fromUnit.rateLabel : _fromUnit.shortLabel,
                  prefixIcon: Icons.swap_horiz_rounded,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),
                const Text(
                  'From Unit',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                UnitSelectorChips(
                  selected: _fromUnit,
                  showRateLabel: _rateMode,
                  onSelected: (unit) => setState(() => _fromUnit = unit),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _rateMode ? 'Equivalent Work Rates' : 'Equivalent Areas',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                ...AreaUnit.values.map((unit) {
                  final converted = conversions[unit] ?? 0;
                  final isSource = unit == _fromUnit;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSource
                          ? AppColors.softGreenSurface
                          : AppColors.scaffoldBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSource
                            ? AppColors.primaryGreen
                            : AppColors.borderSubtle,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            unit.label,
                            style: TextStyle(
                              fontWeight:
                                  isSource ? FontWeight.w700 : FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          '${_formatValue(converted)} ${_rateMode ? unit.rateLabel : unit.shortLabel}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isSource
                                ? AppColors.primaryGreen
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
