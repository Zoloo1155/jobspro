import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/inputs.dart';
import '../../repositories/auth_repository.dart';

class SetPasswordScreen extends ConsumerStatefulWidget {
  const SetPasswordScreen({super.key});
  @override
  ConsumerState<SetPasswordScreen> createState() => _SetPasswordScreenState();
}

class _SetPasswordScreenState extends ConsumerState<SetPasswordScreen> {
  final _p1 = TextEditingController();
  final _p2 = TextEditingController();
  bool _loading = false;

  bool get _len => _p1.text.length >= 8;
  bool get _num => RegExp(r'\d').hasMatch(_p1.text);
  bool get _case => RegExp(r'[a-zа-яөү]', caseSensitive: false).hasMatch(_p1.text);

  Future<void> _save() async {
    if (!(_len && _num && _case)) {
      showSnack(context, 'Нууц үг шаардлага хангахгүй байна', error: true);
      return;
    }
    if (_p1.text != _p2.text) {
      showSnack(context, 'Нууц үг таарахгүй байна', error: true);
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(authRepoProvider).updatePassword(_p1.text);
      if (mounted) context.go('/result/password');
    } on AuthException catch (e) {
      if (mounted) showSnack(context, authMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _rule(String text, bool ok) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(children: [
          Icon(ok ? Icons.check_circle : Icons.radio_button_unchecked, size: 14, color: ok ? AppColors.green : AppColors.red),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(fontSize: 11, color: context.c.textSecondary)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const SizedBox()),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Center(child: Text('Шинэ нууц үг тохируулах', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
            const SizedBox(height: 6),
            Center(child: Text('Бүртгэлээ хамгаалахын тулд аюулгүй нууц үг оруулна уу', textAlign: TextAlign.center, style: TextStyle(color: context.c.textSecondary, fontSize: 12))),
            const SizedBox(height: 24),
            AppTextField(controller: _p1, hint: 'Шинэ нууц үг', icon: Icons.lock_outline, obscure: true, onChanged: (_) => setState(() {})),
            const SizedBox(height: 12),
            AppTextField(controller: _p2, hint: 'Нууц үгээ давтана уу', icon: Icons.lock_outline, obscure: true),
            _rule('Хамгийн багадаа 8 тэмдэгт', _len),
            _rule('Дор хаяж 1 тоо (1-9)', _num),
            _rule('Үсэг агуулсан байх', _case),
            const Spacer(),
            GradientButton(label: 'Үргэлжлүүлэх', loading: _loading, onPressed: _save),
          ]),
        ),
      ),
    );
  }
}
