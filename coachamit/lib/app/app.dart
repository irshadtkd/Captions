import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Usage:
/// Root application widget for Coacha.
///
/// Responsibilities:
/// Configures MaterialApp and app-level providers.
class App extends StatelessWidget {
  /// Creates the root [App] widget.
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppTheme.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: SplashPage(
        viewModel: serviceLocator<SplashViewModel>(),
      ),
    );
  }
}
