import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_state.dart';
import '../../core/labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/inputs.dart';
import '../../repositories/auth_repository.dart';

/// Opened by tapping your own picture at the top-left of the main tabs.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: context.c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 56, height: 56,
              decoration: const BoxDecoration(gradient: AppColors.gradient, shape: BoxShape.circle),
              child: const Icon(Icons.logout_rounded, color: Colors.white),
            ),
            const SizedBox(height: 14),
            const Text('Та одоо гарахдаа итгэлтэй байна уу?', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            OutlineOrangeButton(label: 'Цуцлах', onPressed: () => Navigator.pop(context, false)),
            const SizedBox(height: 10),
            GradientButton(label: 'Гарах', onPressed: () => Navigator.pop(context, true)),
          ]),
        ),
      ),
    );
    if (ok == true) {
      await ref.read(authRepoProvider).signOut();
      ref.invalidate(profileProvider);
      ref.read(selectedUserTypeProvider.notifier).state = null;
      if (context.mounted) context.go('/welcome');
    }
  }

  Future<void> _switchMode(BuildContext context, WidgetRef ref, bool toRecruiter) async {
    await ref.read(authRepoProvider).updateProfile({'user_type': toRecruiter ? 'recruiter' : 'seeker'});
    ref.read(selectedUserTypeProvider.notifier).state = toRecruiter ? 'recruiter' : 'seeker';
    ref.invalidate(profileProvider);
    if (context.mounted) context.go(toRecruiter ? '/r/dashboard' : '/home');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final profile = ref.watch(profileProvider);
    final mode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop()), title: const Text('Профайл')),
      body: SafeArea(
        child: profile.when(
          loading: () => const Center(child: CircularProgressIndicator(color: AppColors.orange)),
          error: (e, _) => StateMessage(icon: Icons.error_outline, title: 'Профайлыг ачаалж чадсангүй', subtitle: '$e'),
          data: (p) {
            if (p == null) return const SizedBox();
            return ListView(padding: const EdgeInsets.all(16), children: [
              Center(
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: c.surfaceAlt,
                  backgroundImage: p.avatarUrl != null ? NetworkImage(p.avatarUrl!) : null,
                  child: p.avatarUrl == null ? const Icon(Icons.person, size: 40) : null,
                ),
              ),
              const SizedBox(height: 10),
              Center(child: Text(p.fullName ?? 'Нэрээ оруулна уу', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
              Center(child: Text(p.isRecruiter ? 'Ажил олгогч' : L.role(p.role), style: TextStyle(color: c.textSecondary, fontSize: 12))),
              if (p.university?.isNotEmpty == true)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Center(child: Text('🎓 ${p.university}', textAlign: TextAlign.center, style: TextStyle(color: c.textSecondary, fontSize: 12))),
                ),
              if (p.location?.isNotEmpty == true)
                Center(child: Text(p.location!, style: TextStyle(color: c.textSecondary, fontSize: 12))),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
                child: Row(children: [
                  _stat(c, '${p.avgRating}', 'Дундаж үнэлгээ'),
                  _stat(c, '${p.hireRate}%', 'Авсан хувь'),
                  _stat(c, '${p.totalJobs}', 'Нийт ажил'),
                ]),
              ),
              const SizedBox(height: 12),
              _tile(c, Icons.swap_horiz_rounded, p.isRecruiter ? 'Ажил горилогчийн горим руу шилжих' : 'Ажил олгогчийн горим руу шилжих',
                  trailing: Switch(value: p.isRecruiter, activeColor: AppColors.orange, onChanged: (v) => _switchMode(context, ref, v))),
              // Theme toggle (dark / light)
              _tile(c, Icons.dark_mode_outlined, 'Харанхуй горим',
                  trailing: Switch(value: mode == ThemeMode.dark, activeColor: AppColors.orange, onChanged: (v) => ref.read(themeModeProvider.notifier).set(v ? ThemeMode.dark : ThemeMode.light))),
              const SizedBox(height: 14),
              const Text('Ерөнхий', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              _tile(c, Icons.person_outline, 'Профайл тохиргоо', onTap: () => context.push('/settings/profile')),
              _tile(c, Icons.location_on_outlined, 'Байршил', onTap: () => context.push('/settings/location')),
              _tile(c, Icons.notifications_outlined, 'Мэдэгдлийн тохиргоо', onTap: () => context.push('/settings/notifications')),
              _tile(c, Icons.account_balance_wallet_outlined, 'Төлбөр авах', onTap: () => showSnack(context, 'Удахгүй нэмэгдэнэ')),
              _tile(c, Icons.privacy_tip_outlined, 'Нууцлалын бодлого', onTap: () => context.push('/privacy')),
              _tile(c, Icons.help_outline, 'Тусламжийн төв', onTap: () => context.push('/help')),
              _tile(c, Icons.logout_rounded, 'Гарах', color: AppColors.red, onTap: () => _logout(context, ref)),
            ]);
          },
        ),
      ),
    );
  }

  Widget _stat(AppPalette c, String v, String l) => Expanded(
        child: Column(children: [
          Text(v, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 2),
          Text(l, textAlign: TextAlign.center, style: TextStyle(color: c.textSecondary, fontSize: 10)),
        ]),
      );

  Widget _tile(AppPalette c, IconData icon, String label, {VoidCallback? onTap, Widget? trailing, Color? color}) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.border)),
        child: ListTile(
          dense: true,
          onTap: onTap,
          leading: Icon(icon, size: 20, color: color ?? AppColors.orange),
          title: Text(label, style: TextStyle(fontSize: 13, color: color)),
          trailing: trailing ?? Icon(Icons.chevron_right, size: 18, color: c.textSecondary),
        ),
      );
}
