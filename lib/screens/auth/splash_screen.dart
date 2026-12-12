import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../repositories/auth_repository.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    final repo = ref.read(authRepoProvider);

    if (repo.currentUser == null) {
      context.go('/welcome');
      return;
    }

    // "Намайг сана" was not ticked -> ask to sign in again on the next app start.
    if (!await SessionPrefs.remember()) {
      await repo.signOut();
      if (mounted) context.go('/welcome');
      return;
    }

    // Remembered: go straight into the app for this account.
    try {
      final p = await repo.fetchProfile();
      if (!mounted) return;
      if (p == null || !p.onboarded) {
        context.go('/profile-setup');
      } else {
        ref.read(selectedUserTypeProvider.notifier).state = p.userType;
        context.go(p.isRecruiter ? '/r/dashboard' : '/home');
      }
    } catch (_) {
      if (mounted) context.go('/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(gradient: AppColors.gradient, borderRadius: BorderRadius.circular(16)),
            alignment: Alignment.center,
            child: const Text('JP', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 12),
          const Text('JobsPro', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 40),
          const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.orange)),
        ]),
      ),
    );
  }
}
