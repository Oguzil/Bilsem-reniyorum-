import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() => runApp(const BilsemApp());

class BilsemApp extends StatelessWidget {
  const BilsemApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BİLSEM Hazırlık',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue)),
      home: const HomeScreen(),
    );
  }
}