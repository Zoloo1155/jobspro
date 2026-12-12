import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/inputs.dart';
import '../../repositories/auth_repository.dart';
import 'sign_up_screen.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});
  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _remember = false;

  Future<void> _submit() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      showSnack(context, 'И-мэйл болон нууц үгээ оруулна уу', error: true);
      return;
    }
    setState(() => _loading = true);
    try {
      final repo = ref.read(authRepoProvider);
      await repo.signIn(_email.text.trim(), _password.text);
      await SessionPrefs.setRemember(_remember);

      var p = await repo.fetchProfile();
      final selected = ref.read(selectedUserTypeProvider);

      // One account can work on both sides; use the side picked on the first screen.
      if (p != null && p.onboarded && selected != null && p.userType != selected) {
        await repo.updateProfile({'user_type': selected});
      }
      ref.invalidate(profileProvider);
      if (!mounted) return;

      if (p == null || !p.onboarded) {
        context.go('/profile-setup');
      } else {
        final type = selected ?? p.userType;
        ref.read(selectedUserTypeProvider.notifier).state = type;
        context.go(type == 'recruiter' ? '/r/dashboard' : '/home');
      }
    } on AuthException catch (e) {
      if (mounted) showSnack(context, authMessage(e), error: true);
    } catch (e) {
      if (mounted) showSnack(context, authMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.canPop() ? context.pop() : context.go('/welcome'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const AuthHeader(title: 'Тавтай морил!', subtitle: 'Өмнөх бүртгэлээрээ нэвтэрнэ үү'),
            const Center(child: RoleChip()),
            const SizedBox(height: 22),
            AppTextField(controller: _email, hint: 'example@mail.com', icon: Icons.email_outlined, keyboard: TextInputType.emailAddress),
            const SizedBox(height: 12),
            AppTextField(controller: _password, hint: 'Нууц үг', icon: Icons.lock_outline, obscure: true),
            const SizedBox(height: 6),
            Row(children: [
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () => setState(() => _remember = !_remember),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: Checkbox(
                        value: _remember,
                        activeColor: AppColors.orange,
                        visualDensity: VisualDensity.compact,
                        onChanged: (v) => setState(() => _remember = v ?? false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('Намайг сана', style: TextStyle(fontSize: 12, color: c.textPrimary)),
                  ]),
                ),
              ),
              const Spacer(),
              TextButton(onPressed: () => context.push('/forgot'), child: Text('Нууц үгээ мартсан?', style: TextStyle(color: c.textSecondary, fontSize: 12))),
            ]),
            const SizedBox(height: 6),
            GradientButton(label: 'Нэвтрэх', loading: _loading, onPressed: _submit),
            Center(child: TextButton(onPressed: () => context.go('/signup'), child: const Text('Бүртгэл үүсгэх', style: TextStyle(color: AppColors.orange, fontSize: 12)))),
            const OrDivider(),
            const SocialButtons(),
          ]),
        ),
      ),
    );
  }
}
