import 'package:flutter/material.dart';
import 'home_screen.dart';

void main() {
  runApp(const EducationFairApp());
}

class EducationFairApp extends StatelessWidget {
  const EducationFairApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EduFair Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}