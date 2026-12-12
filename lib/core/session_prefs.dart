import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Эхний дэлгэцэнд сонгосон төрөл: 'seeker' (ажил горилогч) | 'recruiter' (ажил олгогч).
class RoleNotifier extends StateNotifier<String?> {
  RoleNotifier() : super(null) {
    _load();
  }
  static const _key = 'chosen_role';

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    state = p.getString(_key);
  }

  Future<void> set(String role) async {
    state = role;
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, role);
  }
}

final roleProvider = StateNotifierProvider<RoleNotifier, String?>((ref) => RoleNotifier());

/// "Намайг сана" сонголт. Нууц үгийг хэзээ ч хадгалахгүй, зөвхөн сонголт болон имэйлийг хадгална.
class SessionPrefs {
  static const _remember = 'remember_me';
  static const _email = 'remembered_email';

  /// Тохируулаагүй бол (жишээ нь шинээр бүртгүүлсэн) нэвтэрсэн хэвээр үлдэнэ.
  static Future<bool> remember() async => (await SharedPreferences.getInstance()).getBool(_remember) ?? true;

  static Future<String?> rememberedEmail() async => (await SharedPreferences.getInstance()).getString(_email);

  static Future<void> save({required bool remember, String? email}) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_remember, remember);
    if (remember && email != null && email.isNotEmpty) {
      await p.setString(_email, email);
    } else {
      await p.remove(_email);
    }
  }
}
