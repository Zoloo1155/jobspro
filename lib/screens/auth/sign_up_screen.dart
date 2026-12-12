import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/inputs.dart';
import '../../repositories/auth_repository.dart';

class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const AuthHeader({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(gradient: AppColors.gradient, borderRadius: BorderRadius.circular(12)),
        alignment: Alignment.center,
        child: const Text('JP', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
      ),
      const SizedBox(height: 6),
      const Text('JobsPro', style: TextStyle(fontSize: 12)),
      const SizedBox(height: 20),
      Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: context.c.textSecondary, fontSize: 12)),
    ]);
  }
}

/// Shows which side the person picked on the first screen.
class RoleChip extends ConsumerWidget {
  const RoleChip({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sel = ref.watch(selectedUserTypeProvider);
    if (sel == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: GestureDetector(
        onTap: () => context.go('/welcome'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: AppColors.orange.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(sel == 'recruiter' ? Icons.business_center_rounded : Icons.person_search_rounded, size: 14, color: AppColors.orange),
            const SizedBox(width: 6),
            Text(sel == 'recruiter' ? 'Ажил олгогч' : 'Ажил горилогч', style: const TextStyle(color: AppColors.orange, fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(width: 6),
            const Text('· Солих', style: TextStyle(color: AppColors.orange, fontSize: 11)),
          ]),
        ),
      ),
    );
  }
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(children: [
          const Expanded(child: Divider()),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('ЭСВЭЛ', style: TextStyle(color: context.c.textSecondary, fontSize: 11))),
          const Expanded(child: Divider()),
        ]),
      );
}

class SocialButtons extends ConsumerWidget {
  const SocialButtons({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(authRepoProvider);
    return Column(children: [
      SocialButton(label: 'Google-ээр үргэлжлүүлэх', icon: Icons.g_mobiledata_rounded, onPressed: () => repo.signInWithProvider(OAuthProvider.google)),
      const SizedBox(height: 10),
      SocialButton(label: 'Apple-ээр үргэлжлүүлэх', icon: Icons.apple, onPressed: () => repo.signInWithProvider(OAuthProvider.apple)),
    ]);
  }
}

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});
  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _loading = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      // Эхний дэлгэцэнд сонгосон төрөл (ажил горилогч / ажил олгогч) бүртгэлтэй хамт хадгалагдана.
      final role = ref.read(selectedUserTypeProvider) ?? 'seeker';
      final res = await ref.read(authRepoProvider).signUp(_email.text.trim(), _password.text, role);
      await SessionPrefs.setRemember(true);
      if (!mounted) return;
      // If email confirmation is OFF in Supabase, a session exists immediately.
      if (res.session != null) {
        context.go('/profile-setup');
      } else {
        context.push('/otp', extra: {'email': _email.text.trim(), 'recovery': false});
      }
    } on AuthException catch (e) {
      if (mounted) showSnack(context, authMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.canPop() ? context.pop() : context.go('/welcome'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: Column(children: [
              const AuthHeader(title: 'Бүртгэл үүсгэх', subtitle: 'Шинэ бүртгэл үүсгэнэ үү'),
              const RoleChip(),
              const SizedBox(height: 24),
              AppTextField(
                controller: _email, hint: 'example@mail.com', icon: Icons.email_outlined, keyboard: TextInputType.emailAddress,
                validator: (v) => (v == null || !v.contains('@')) ? 'Зөв и-мэйл хаяг оруулна уу' : null,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _password, hint: 'Нууц үг', icon: Icons.lock_outline, obscure: true,
                validator: (v) => (v == null || v.length < 8) ? 'Хамгийн багадаа 8 тэмдэгт' : null,
              ),
              const SizedBox(height: 16),
              GradientButton(label: 'Бүртгэл үүсгэх', loading: _loading, onPressed: _submit),
              TextButton(onPressed: () => context.go('/signin'), child: const Text('Надад бүртгэл байгаа', style: TextStyle(color: AppColors.orange, fontSize: 12))),
              const OrDivider(),
              const SocialButtons(),
            ]),
          ),
        ),
      ),
    );
  }
}
