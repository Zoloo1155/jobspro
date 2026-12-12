import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/jobs_repository.dart';
import '../theme/app_colors.dart';

/// Your own profile picture (top-left of every main tab). Tap to open your profile.
class ProfileAvatarButton extends ConsumerWidget {
  final double radius;
  const ProfileAvatarButton({super.key, this.radius = 18});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(profileProvider).valueOrNull;
    return GestureDetector(
      onTap: () => context.push('/profile'),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.orange, width: 1.5)),
        child: CircleAvatar(
          radius: radius,
          backgroundColor: context.c.surfaceAlt,
          backgroundImage: p?.avatarUrl != null ? NetworkImage(p!.avatarUrl!) : null,
          child: p?.avatarUrl == null ? Icon(Icons.person, size: radius, color: context.c.textSecondary) : null,
        ),
      ),
    );
  }
}

/// Bell with a badge for unread notifications.
class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(notificationsProvider).valueOrNull?.where((n) => n['read'] != true).length ?? 0;
    return IconButton(
      onPressed: () => context.push('/notifications'),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 9 ? '9+' : '$unread'),
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

/// Header for tabs: profile picture on the left, title in the middle, bell on the right.
class TabHeader extends StatelessWidget {
  final String title;
  const TabHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
      child: Row(children: [
        const SizedBox(width: 48, child: Align(alignment: Alignment.centerLeft, child: ProfileAvatarButton())),
        Expanded(child: Center(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)))),
        const SizedBox(width: 48, child: NotificationBell()),
      ]),
    );
  }
}
