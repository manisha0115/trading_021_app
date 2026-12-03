
import 'package:flutter/material.dart';
import 'package:trading_021_app/app/theme/app_theme.dart';


import '../features/auth/pages/pin_screen.dart';
import '../features/navigation/trading_home_screen.dart';

/// Set to false to skip the PIN screen (e.g. on desktop/web where secure
/// storage needs extra platform setup).
const bool kEnablePinLock = true;

class TradingApp extends StatelessWidget {
  const TradingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      themeMode: ThemeMode.system,
      

      home: kEnablePinLock ? const PinLockScreen() : const TradingHomeScreen(),
    );
  }
}
