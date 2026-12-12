import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/inputs.dart';
import '../../repositories/auth_repository.dart';
import 'sign_up_screen.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _email = TextEditingController();
  bool _loading = false;

  Future<void> _send() async {
    if (!_email.text.contains('@')) {
      showSnack(context, 'Зөв и-мэйл хаяг оруулна уу', error: true);
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(authRepoProvider).sendRecoveryOtp(_email.text.trim());
      if (mounted) context.push('/otp', extra: {'email': _email.text.trim(), 'recovery': true});
    } on AuthException catch (e) {
      if (mounted) showSnack(context, authMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop())),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const Text('Нууц үг сэргээх', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('И-мэйл хаягаа оруулбал бид нэг удаагийн\nкод илгээнэ', textAlign: TextAlign.center, style: TextStyle(color: context.c.textSecondary, fontSize: 12)),
            const SizedBox(height: 24),
            AppTextField(controller: _email, hint: 'example@mail.com', icon: Icons.email_outlined, keyboard: TextInputType.emailAddress),
            const SizedBox(height: 14),
            GradientButton(label: 'Код илгээх', loading: _loading, onPressed: _send),
            const OrDivider(),
            const SocialButtons(),
          ]),
        ),
      ),
    );
  }
}
