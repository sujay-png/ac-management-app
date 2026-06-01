import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'widgets/app_shell.dart';

class CoolCareApp extends StatelessWidget {
  const CoolCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.select<AppState, bool>((s) => s.isDarkMode);
    return MaterialApp(
      title: 'CoolCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: const _AppRouter(),
    );
  }
}

class _AppRouter extends StatelessWidget {
  const _AppRouter();

  @override
  Widget build(BuildContext context) {
    final view = context.select<AppState, AppView>((s) => s.currentView);
    return switch (view) {
      AppView.splash => const SplashScreen(),
      AppView.login  => const LoginScreen(),
      AppView.main   => const AppShell(),
    };
  }
}
