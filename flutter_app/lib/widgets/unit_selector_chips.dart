import 'package:flutter/material.dart';

import '../models/area_unit.dart';
import '../theme/app_colors.dart';

/// Horizontal scrollable chip selector for agricultural area/rate units.
class UnitSelectorChips extends StatelessWidget {
  const UnitSelectorChips({
    super.key,
    required this.selected,
    required this.onSelected,
    this.showRateLabel = false,
  });

  final AreaUnit selected;
  final ValueChanged<AreaUnit> onSelected;
  final bool showRateLabel;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AreaUnit.values.map((unit) {
        final isSelected = unit == selected;
        return ChoiceChip(
          label: Text(showRateLabel ? unit.rateLabel : unit.label),
          selected: isSelected,
          onSelected: (_) => onSelected(unit),
          selectedColor: AppColors.softGreenSurface,
          labelStyle: TextStyle(
            color: isSelected ? AppColors.primaryGreen : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
          side: BorderSide(
            color: isSelected ? AppColors.primaryGreen : AppColors.borderSubtle,
          ),
        );
      }).toList(),
    );
  }
}
