import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';

/// First screen: pick who you are, then Бүртгүүлэх / Нэвтрэх appear.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  void _select(WidgetRef ref, String type) {
    ref.read(selectedUserTypeProvider.notifier).state = type;
    SessionPrefs.setRole(type);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final selected = ref.watch(selectedUserTypeProvider);

    Widget card(String type, IconData icon, String title, String sub) {
      final on = selected == type;
      return Expanded(
        child: GestureDetector(
          onTap: () => _select(ref, type),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
            decoration: BoxDecoration(
              color: on ? AppColors.orange.withOpacity(0.12) : c.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: on ? AppColors.orange : c.border, width: on ? 2 : 1),
            ),
            child: Column(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: on ? AppColors.gradient : null,
                  color: on ? null : c.surfaceAlt,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon,
                    color: on ? Colors.white : AppColors.orange, size: 26),
              ),
              const SizedBox(height: 12),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 4),
              Text(sub,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.textSecondary, fontSize: 11)),
            ]),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(20)),
                  alignment: Alignment.center,
                  child: const Text('JP',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 20),
                const Text('Танд тохирсон ажлыг ол',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text('Дуртай ажлаа, хүссэн цагтаа,\nхурдан шуурхай.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: c.textSecondary, fontSize: 13)),
                const SizedBox(height: 32),
                const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Та хэн бэ?',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15))),
                const SizedBox(height: 12),
                IntrinsicHeight(
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        card('seeker', Icons.person_search_rounded,
                            'Ажил горилогч', 'Ажил хайж байна'),
                        const SizedBox(width: 12),
                        card('recruiter', Icons.business_center_rounded,
                            'Ажил олгогч', 'Ажилтан хайж байна'),
                      ]),
                ),
                const SizedBox(height: 24),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: selected == null
                      ? Text('Үргэлжлүүлэхийн тулд дээрээс сонголтоо хийнэ үү',
                          key: const ValueKey('hint'),
                          textAlign: TextAlign.center,
                          style:
                              TextStyle(color: c.textSecondary, fontSize: 12))
                      : Column(key: const ValueKey('actions'), children: [
                          GradientButton(
                              label: 'Бүртгүүлэх',
                              onPressed: () => context.push('/signup')),
                          const SizedBox(height: 10),
                          OutlineOrangeButton(
                              label: 'Нэвтрэх',
                              onPressed: () => context.push('/signin')),
                        ]),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
