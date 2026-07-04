import 'package:flutter/material.dart';

import 'data/demo_case.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

class QuantumDetectiveApp extends StatelessWidget {
  const QuantumDetectiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kuantum Dedektif',
      theme: AppTheme.darkTheme,
      home: HomeScreen(detectiveCases: DemoCases.all),
    );
  }
}
