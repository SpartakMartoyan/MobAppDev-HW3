import 'package:flutter/material.dart';
import 'screens/grade_calculator_page.dart';

void main() => runApp(const FinalGradeApp());

class FinalGradeApp extends StatelessWidget {
  const FinalGradeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Final Grade Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo)),
      home: const GradeCalculatorPage(),
    );
  }
}
