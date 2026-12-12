import 'package:supabase_flutter/supabase_flutter.dart';

/// Алдааг хэрэглэгчид ойлгомжтой Монгол текст болгоно.
String errorText(Object e) {
  if (e is AuthException) return _auth(e.message);
  if (e is PostgrestException) {
    if (e.code == '23505') return 'Энэ үйлдэл аль хэдийн хийгдсэн байна';
    if (e.code == '42501') return 'Танд энэ үйлдлийг хийх эрх алга';
    return e.message;
  }
  final s = '$e';
  if (s.contains('SocketException') || s.contains('ClientException') || s.contains('Failed host lookup')) {
    return 'Интернет холболтоо шалгана уу';
  }
  return 'Алдаа гарлаа: $s';
}

String _auth(String message) {
  final s = message.toLowerCase();
  if (s.contains('token') || s.contains('otp')) return 'Код буруу эсвэл хугацаа нь дууссан байна';
  if (s.contains('invalid login')) return 'Имэйл эсвэл нууц үг буруу байна';
  if (s.contains('not confirmed')) return 'Имэйл хаяг баталгаажаагүй байна';
  if (s.contains('already registered') || s.contains('already been registered')) {
    return 'Энэ имэйл хаяг аль хэдийн бүртгэлтэй байна';
  }
  if (s.contains('rate limit') || s.contains('security purposes')) {
    return 'Хэт олон удаа оролдлоо. Түр хүлээгээд дахин оролдоно уу';
  }
  if (s.contains('same password') || s.contains('different from the old')) {
    return 'Шинэ нууц үг хуучин нууц үгээс өөр байх ёстой';
  }
  if (s.contains('password')) return 'Нууц үг шаардлага хангахгүй байна';
  if (s.contains('valid email') || s.contains('invalid email')) return 'Имэйл хаяг буруу байна';
  return 'Алдаа гарлаа: $message';
}
