import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';

/// Generic "success" screen (preferences saved / password changed / application sent / job posted).
class ResultScreen extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String buttonLabel;
  final String route;
  const ResultScreen({super.key, required this.icon, required this.title, required this.message, required this.buttonLabel, required this.route});

  factory ResultScreen.fromKind(String kind) {
    switch (kind) {
      case 'password':
        return const ResultScreen(icon: Icons.lock_outline_rounded, title: 'Нууц үг солигдлоо!', message: 'Таны бүртгэл шинэ нууц үгээр аюулгүй болсон.', buttonLabel: 'Нэвтрэх', route: '/signin');
      case 'prefs':
        return const ResultScreen(icon: Icons.notifications_active_outlined, title: 'Тохиргоо хадгалагдлаа!', message: 'Таны сонголтыг амжилттай хадгаллаа.', buttonLabel: 'Ажил үзэх', route: '/home');
      case 'applied':
        return const ResultScreen(icon: Icons.task_alt_rounded, title: 'Өргөдөл илгээгдлээ', message: 'Та энэ ажилд өргөдөл илгээлээ. Дараагийн алхмын талаар бид танд мэдэгдэнэ.', buttonLabel: 'Өөр ажил үзэх', route: '/home');
      case 'job-posted':
        return const ResultScreen(icon: Icons.campaign_outlined, title: 'Ажлын зар нийтлэгдлээ!', message: 'Таны ажлын зар одоо идэвхтэй бөгөөд тохирох горилогчдод харагдана.', buttonLabel: 'Самбар руу очих', route: '/r/dashboard');
      default:
        return const ResultScreen(icon: Icons.check, title: 'Амжилттай', message: '', buttonLabel: 'Үргэлжлүүлэх', route: '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const Spacer(flex: 2),
            Container(
              width: 130, height: 130,
              decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.orange.withOpacity(0.12)),
              child: Icon(icon, size: 60, color: AppColors.orange),
            ),
            const SizedBox(height: 24),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: TextStyle(color: context.c.textSecondary, fontSize: 12)),
            const Spacer(flex: 3),
            GradientButton(label: buttonLabel, onPressed: () => context.go(route)),
          ]),
        ),
      ),
    );
  }
}
