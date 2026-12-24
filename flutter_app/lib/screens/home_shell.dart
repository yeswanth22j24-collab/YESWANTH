import 'package:flutter/material.dart';

import '../models/calculation_results.dart';
import '../models/work_log_entry.dart';
import '../services/tractor_calculator_service.dart';
import '../services/unit_converter_service.dart';
import '../services/work_log_storage_service.dart';
import 'fuel_cost_screen.dart';
import 'time_estimator_screen.dart';
import 'unit_converter_screen.dart';
import 'work_log_screen.dart';
import 'work_rate_screen.dart';

/// Main application shell hosting all five tractor productivity functions.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final TractorCalculatorService _calculator = const TractorCalculatorService();
  final UnitConverterService _converter = const UnitConverterService();
  final WorkLogStorageService _storage = const WorkLogStorageService();

  int _selectedIndex = 0;
  List<WorkLogEntry> _entries = [];
  WorkRateResult? _latestRateResult;

  static const List<String> _titles = [
    'Work Rate Calculator',
    'Time to Complete',
    'Fuel & Cost Estimator',
    'Unit Converter',
    'Work Log & History',
  ];

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final loaded = await _storage.loadEntries();
    if (!mounted) return;
    setState(() => _entries = loaded);
  }

  Future<void> _handleSaveLog(WorkLogEntry entry) async {
    final updated = await _storage.addEntry(_entries, entry);
    if (!mounted) return;
    setState(() => _entries = updated);
  }

  Future<void> _handleDeleteLog(String id) async {
    final updated = await _storage.deleteEntry(_entries, id);
    if (!mounted) return;
    setState(() => _entries = updated);
  }

  Future<void> _handleClearAllLogs() async {
    await _storage.clearAll();
    if (!mounted) return;
    setState(() => _entries = []);
  }

  void _handleRateCalculated(WorkRateResult result) {
    setState(() => _latestRateResult = result);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      WorkRateScreen(
        calculator: _calculator,
        onSaveLog: _handleSaveLog,
        onRateCalculated: _handleRateCalculated,
      ),
      TimeEstimatorScreen(
        calculator: _calculator,
        latestRateResult: _latestRateResult,
      ),
      FuelCostScreen(
        calculator: _calculator,
      ),
      UnitConverterScreen(
        converter: _converter,
      ),
      WorkLogScreen(
        entries: _entries,
        calculator: _calculator,
        onDelete: _handleDeleteLog,
        onClearAll: _handleClearAllLogs,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.agriculture_rounded, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _titles[_selectedIndex],
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.speed_outlined),
            selectedIcon: Icon(Icons.speed_rounded),
            label: 'Rate',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer_rounded),
            label: 'Time',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_gas_station_outlined),
            selectedIcon: Icon(Icons.local_gas_station_rounded),
            label: 'Fuel',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz_outlined),
            selectedIcon: Icon(Icons.swap_horiz_rounded),
            label: 'Convert',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'Log',
          ),
        ],
      ),
    );
  }
}
