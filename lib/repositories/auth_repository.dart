import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile.dart';

final supabaseProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);

/// Emits on every sign-in / sign-out / token refresh.
final authStateProvider = StreamProvider<AuthState>((ref) => ref.watch(supabaseProvider).auth.onAuthStateChange);

class AuthRepository {
  final SupabaseClient _db;
  AuthRepository(this._db);

  User? get currentUser => _db.auth.currentUser;

  /// [role] ('seeker' | 'recruiter') бүртгэлийн metadata-д орж, профайлын user_type болно.
  Future<AuthResponse> signUp(String email, String password, String role) =>
      _db.auth.signUp(email: email, password: password, data: {'user_type': role});

  Future<AuthResponse> signIn(String email, String password) => _db.auth.signInWithPassword(email: email, password: password);

  Future<void> signOut() => _db.auth.signOut();

  /// OTP flows (email verification + forgot password).
  Future<void> sendRecoveryOtp(String email) => _db.auth.resetPasswordForEmail(email);

  Future<AuthResponse> verifySignupOtp(String email, String token) =>
      _db.auth.verifyOTP(email: email, token: token, type: OtpType.signup);

  Future<AuthResponse> verifyRecoveryOtp(String email, String token) =>
      _db.auth.verifyOTP(email: email, token: token, type: OtpType.recovery);

  Future<void> resendSignupOtp(String email) => _db.auth.resend(type: OtpType.signup, email: email);

  Future<void> updatePassword(String password) => _db.auth.updateUser(UserAttributes(password: password));

  /// Google / Apple (requires provider setup in Supabase dashboard).
  Future<void> signInWithProvider(OAuthProvider provider) =>
      _db.auth.signInWithOAuth(provider, redirectTo: 'io.jobspro.app://login-callback');

  Future<Profile?> fetchProfile([String? id]) async {
    final uid = id ?? currentUser?.id;
    if (uid == null) return null;
    final row = await _db.from('profiles').select().eq('id', uid).maybeSingle();
    return row == null ? null : Profile.fromMap(row);
  }

  Future<void> updateProfile(Map<String, dynamic> values) async {
    await _db.from('profiles').update(values).eq('id', currentUser!.id);
  }

  Future<String> uploadAvatar(Uint8List bytes, String ext) async {
    final uid = currentUser!.id;
    final path = '$uid/avatar.$ext';
    await _db.storage.from('avatars').uploadBinary(path, bytes, fileOptions: const FileOptions(upsert: true));
    final url = _db.storage.from('avatars').getPublicUrl(path);
    return '$url?t=${DateTime.now().millisecondsSinceEpoch}';
  }
}

final authRepoProvider = Provider((ref) => AuthRepository(ref.watch(supabaseProvider)));

/// Any user's profile by id (used for chat avatars, employer card, etc.).
final profileByIdProvider = FutureProvider.autoDispose.family<Profile?, String>(
  (ref, id) => ref.watch(authRepoProvider).fetchProfile(id),
);

/// Mongolian text for the usual Supabase auth errors.
String authMessage(Object e) {
  final msg = e is AuthException ? e.message : '$e';
  final m = msg.toLowerCase();
  if (m.contains('invalid login credentials')) return 'И-мэйл эсвэл нууц үг буруу байна';
  if (m.contains('email not confirmed')) return 'И-мэйл хаяг баталгаажаагүй байна';
  if (m.contains('already registered') || m.contains('already been registered')) return 'Энэ и-мэйл хаяг бүртгэлтэй байна';
  if (m.contains('token has expired') || m.contains('invalid') && m.contains('token')) return 'Код буруу эсвэл хугацаа дууссан байна';
  if (m.contains('at least') && m.contains('password')) return 'Нууц үг хамгийн багадаа 8 тэмдэгттэй байх ёстой';
  if (m.contains('different from the old')) return 'Шинэ нууц үг хуучнаасаа өөр байх ёстой';
  if (m.contains('rate limit') || m.contains('too many')) return 'Хэт олон оролдлого хийлээ. Түр хүлээгээд дахин оролдоно уу';
  if (m.contains('network') || m.contains('socket') || m.contains('failed host lookup')) return 'Интернэт холболтоо шалгана уу';
  return msg;
}

final profileProvider = FutureProvider<Profile?>((ref) async {
  ref.watch(authStateProvider); // refresh when session changes
  return ref.watch(authRepoProvider).fetchProfile();
});
