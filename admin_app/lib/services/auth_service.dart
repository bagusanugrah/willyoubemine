import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'supabase_service.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  static const String _keyLocalPasscode = 'cached_passcode';
  static const String defaultPasscode = 'password123';

  Future<String> getCurrentPasscode() async {
    // 1. Check from Supabase if connected
    try {
      final config = await SupabaseService().fetchConfig();
      if (config.authPasscode.isNotEmpty) {
        return config.authPasscode;
      }
    } catch (_) {}

    // 2. Fallback to local storage
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLocalPasscode) ?? defaultPasscode;
  }

  Future<bool> verifyPasscode(String input) async {
    final current = await getCurrentPasscode();
    if (input.trim() == current.trim()) {
      _isAuthenticated = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> updatePasscode(String newPasscode) async {
    if (newPasscode.trim().isEmpty) return false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLocalPasscode, newPasscode.trim());

    // Update in Supabase
    try {
      final config = await SupabaseService().fetchConfig();
      final updatedConfig = config.copyWith(authPasscode: newPasscode.trim());
      await SupabaseService().updateConfig(updatedConfig);
    } catch (e) {
      debugPrint('Error syncing updated passcode to Supabase: $e');
    }

    notifyListeners();
    return true;
  }

  void lock() {
    _isAuthenticated = false;
    notifyListeners();
  }
}
