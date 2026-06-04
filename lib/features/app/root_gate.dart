import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_screen.dart';
import '../dashboard/app_shell_screen.dart';
import '../onboarding/splash_screen.dart';
import '../onboarding/welcome_screen.dart';
import 'app_providers.dart';

class RootGate extends ConsumerStatefulWidget {
  const RootGate({super.key});

  @override
  ConsumerState<RootGate> createState() => _RootGateState();
}

class _RootGateState extends ConsumerState<RootGate> {
  bool _showSplash = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 4200), () {
      if (mounted) {
        setState(() => _showSplash = false);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);

    final Widget child;
    if (_showSplash) {
      child = const SplashScreen();
    } else if (!settings.hasSeenOnboarding) {
      child = const WelcomeScreen();
    } else if (!settings.isAuthenticated) {
      child = const AuthScreen();
    } else {
      child = const AppShellScreen();
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 550),
      child: KeyedSubtree(
        key: ValueKey('${_showSplash}_${settings.hasSeenOnboarding}_${settings.isAuthenticated}'),
        child: child,
      ),
    );
  }
}
