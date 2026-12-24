import 'package:flutter/material.dart';

import '../models/calculation_results.dart';
import '../models/work_log_entry.dart';
import '../services/tractor_calculator_service.dart';
import '../theme/app_colors.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/productivity_badge.dart';
import '../widgets/result_metric_card.dart';

/// Function 5: Displays saved offline work logs, summary KPIs, and ratings.
class WorkLogScreen extends StatefulWidget {
  const WorkLogScreen({
    super.key,
    required this.entries,
    required this.calculator,
    required this.onDelete,
    required this.onClearAll,
  });

  final List<WorkLogEntry> entries;
  final TractorCalculatorService calculator;
  final Future<void> Function(String id) onDelete;
  final Future<void> Function() onClearAll;

  @override
  State<WorkLogScreen> createState() => _WorkLogScreenState();
}

class _WorkLogScreenState extends State<WorkLogScreen> {
  String _selectedOperation = 'All';

  String _formatDate(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month/${dt.year}  $hour:$minute';
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all work logs?'),
        content: const Text(
          'This removes every saved tractor job from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.onClearAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.entries.isEmpty) {
      return const EmptyStateView(
        icon: Icons.history_rounded,
        title: 'No work logs saved yet',
        message:
            'Calculate a tractor work rate on the Rate tab and tap "Save to Work Log" to track productivity over time.',
      );
    }

    final filtered = _selectedOperation == 'All'
        ? widget.entries
        : widget.entries
            .where((entry) => entry.operation == _selectedOperation)
            .toList();

    final WorkLogSummary summary = widget.calculator.summarizeLogs(filtered);
    final operations = [
      'All',
      ...{for (final e in widget.entries) e.operation},
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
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
                        '5. Work Log Summary',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _confirmClearAll,
                      icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                      label: const Text('Clear'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ResultMetricCard(
                        title: 'Avg Work Rate',
                        value:
                            '${summary.averageAcresPerHour.toStringAsFixed(2)} ac/hr',
                        highlighted: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ResultMetricCard(
                        title: 'Total Area',
                        value:
                            '${summary.totalAreaAcres.toStringAsFixed(2)} ac',
                        subtitle:
                            '${summary.totalJobs} jobs · ${summary.totalHours.toStringAsFixed(1)} hrs',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: operations.map((op) {
                      final isSelected = op == _selectedOperation;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(op),
                          selected: isSelected,
                          onSelected: (_) =>
                              setState(() => _selectedOperation = op),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...filtered.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.operation,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        ProductivityBadge(rating: entry.rating, compact: true),
                        IconButton(
                          tooltip: 'Delete entry',
                          onPressed: () => widget.onDelete(entry.id),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${entry.workRate.toStringAsFixed(2)} ${entry.unit.rateLabel}  •  '
                      '${entry.area.toStringAsFixed(2)} ${entry.unit.shortLabel} in ${entry.hoursWorked.toStringAsFixed(2)} hrs',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                    if (entry.notes.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        entry.notes,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      _formatDate(entry.createdAt),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
