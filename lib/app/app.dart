
import 'package:flutter/material.dart';
import 'package:trading_021_app/app/theme/app_theme.dart';


import '../features/auth/pages/pin_screen.dart';

class TradingApp extends StatelessWidget {
  const TradingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      themeMode: ThemeMode.system,

      home: const PinLockScreen(),
    );
  }
}
