import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 'seeker' (Ажил горилогч) or 'recruiter' (Ажил олгогч), chosen on the first screen.
final selectedUserTypeProvider = StateProvider<String?>((ref) => null);

/// Small on-device preferences: "Намайг сана" and the last chosen user type.
class SessionPrefs {
  static const _rememberKey = 'remember_me';
  static const _roleKey = 'selected_user_type';

  /// Defaults to true so people who were already signed in stay signed in.
  static Future<bool> remember() async {
    try {
      final p = await SharedPreferences.getInstance();
      return p.getBool(_rememberKey) ?? true;
    } catch (_) {
      return true;
    }
  }

  static Future<void> setRemember(bool v) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_rememberKey, v);
    } catch (_) {}
  }

  static Future<String?> role() async {
    try {
      final p = await SharedPreferences.getInstance();
      return p.getString(_roleKey);
    } catch (_) {
      return null;
    }
  }

  static Future<void> setRole(String v) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_roleKey, v);
    } catch (_) {}
  }
}
