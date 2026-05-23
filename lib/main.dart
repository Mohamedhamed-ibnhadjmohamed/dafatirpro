import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'presentation/screens/splash_screen.dart';

void main() {
  runApp(const DafatirProApp());
}

/// ==========================================
/// 🚀 ROOT APP
/// ==========================================
class DafatirProApp extends StatelessWidget {
  const DafatirProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,

      title: "DafatirPro / دفاتر برو",

      home: const SplashScreen(),
    );
  }
}
