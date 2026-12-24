import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

/// Root widget configuring the Material 3 theme and five-tab navigation shell.
class TractorWorkRateApp extends StatelessWidget {
  const TractorWorkRateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tractor Work Rate Calculator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const HomeShell(),
    );
  }
}
