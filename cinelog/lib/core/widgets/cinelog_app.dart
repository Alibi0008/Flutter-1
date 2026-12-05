import 'package:cinelog/core/routes.dart';
import 'package:cinelog/core/widgets/home_shell.dart';
import 'package:cinelog/features/auth/state/auth_notifier.dart';
import 'package:cinelog/features/auth/ui/login_screen.dart';
import 'package:cinelog/features/auth/ui/onboarding_screen.dart';
import 'package:cinelog/features/settings/state/settings_notifier.dart';
import 'package:cinelog/features/settings/ui/about_screen.dart';
import 'package:cinelog/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Root MaterialApp with auth gate, streaming theme, and 401/sign-out route reset.
class CineLogApp extends StatefulWidget {
  const CineLogApp({super.key});

  @override
  State<CineLogApp> createState() => _CineLogAppState();
}

class _CineLogAppState extends State<CineLogApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  bool _wasAuthenticated = false;

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<SettingsNotifier>().isDarkMode;
    final auth = context.watch<AuthNotifier>();
    if (_wasAuthenticated && !auth.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigatorKey.currentState?.popUntil((route) => route.isFirst);
      });
    }
    _wasAuthenticated = auth.isAuthenticated;

    return MaterialApp(
      title: 'CineLog',
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: _resolveHome(auth),
      routes: <String, WidgetBuilder>{Routes.about: (_) => const AboutScreen()},
    );
  }

  Widget _resolveHome(AuthNotifier auth) {
    if (!auth.hasSeenOnboarding) {
      return const OnboardingScreen();
    }
    if (!auth.isAuthenticated) {
      return const LoginScreen();
    }
    return const HomeShell();
  }
}
