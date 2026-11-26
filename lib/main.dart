import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'providers/app_state.dart';
import 'screens/main_navigation_screen.dart';

void main() {
  runApp(const DapurPintarApp());
}

class DapurPintarApp extends StatefulWidget {
  const DapurPintarApp({super.key});

  @override
  State<DapurPintarApp> createState() => _DapurPintarAppState();
}

class _DapurPintarAppState extends State<DapurPintarApp> {
  final AppState _appState = AppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dapur Pintar',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: MainNavigationScreen(appState: _appState),
    );
  }
}
