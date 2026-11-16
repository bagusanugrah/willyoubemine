import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'passcode_screen.dart';
import 'dashboard_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> with WidgetsBindingObserver {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _authService.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _authService.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Whenever app is paused/hidden, lock it so reopening requires passcode
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _authService.lock();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_authService.isAuthenticated) {
      return const DashboardScreen();
    }
    return const PasscodeScreen();
  }
}
