import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_colors.dart';
import '../repositories/auth_repository.dart';
import '../repositories/chat_repository.dart';

/// Табын чиглэл: +1 = баруун талын таб руу, -1 = зүүн талын таб руу шилжиж байна.
class TabNav {
  static int dir = 1;
}

/// Табын хуудас: шинэ хуудас шилжих чиглэлийн талаас орж ирээд, хуучин нь эсрэг талруу гарна.
Page<void> tabPage(GoRouterState state, Widget child) {
  final enterDir = TabNav.dir; // шилжилт эхлэх мөчийн чиглэл
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final inCurve =
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      final outCurve = CurvedAnimation(
          parent: secondaryAnimation, curve: Curves.easeOutCubic);
      return SlideTransition(
        // хуучин хуудас: төвөөс эсрэг тал руу гарна
        position: Tween<Offset>(
                begin: Offset.zero, end: Offset(-0.18 * TabNav.dir, 0))
            .animate(outCurve),
        child: FadeTransition(
          opacity: Tween<double>(begin: 1, end: 0).animate(outCurve),
          child: SlideTransition(
            // шинэ хуудас: шилжих чиглэлийн талаас орж ирнэ
            position: Tween<Offset>(
                    begin: Offset(0.18 * enterDir, 0), end: Offset.zero)
                .animate(inCurve),
            child: FadeTransition(opacity: inCurve, child: child),
          ),
        ),
      );
    },
  );
}

/// Доод цэс (3 таб) — Messenger шиг хөвөгч, дугуйрсан хэлбэртэй.
/// Профайлыг зүүн дээд буланд байгаа өөрийн зургаар нээнэ.
class MainShell extends ConsumerWidget {
  final String location;
  final Widget child;
  const MainShell({super.key, required this.location, required this.child});

  static const _seeker = [
    ('/home', Icons.home_outlined, Icons.home_rounded, 'Нүүр'),
    (
      '/dashboard',
      Icons.assignment_outlined,
      Icons.assignment,
      'Миний өргөдөл'
    ),
    ('/chats', Icons.chat_bubble_outline, Icons.chat_bubble, 'Чат'),
  ];
  static const _recruiter = [
    (
      '/r/dashboard',
      Icons.grid_view_outlined,
      Icons.grid_view_rounded,
      'Самбар'
    ),
    ('/r/jobs', Icons.work_outline, Icons.work, 'Бүх ажил'),
    ('/chats', Icons.chat_bubble_outline, Icons.chat_bubble, 'Чат'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final isRecruiter = ref.watch(profileProvider).valueOrNull?.isRecruiter ??
        location.startsWith('/r/');
    final tabs = isRecruiter ? _recruiter : _seeker;
    final unread = ref.watch(unreadChatCountProvider);
    final found = tabs.indexWhere((t) => location.startsWith(t.$1));
    final int index = found < 0 ? 0 : found;

    return Scaffold(
      body: child,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          child: Container(
            height: 64,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: c.border),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 18,
                    offset: const Offset(0, 6)),
              ],
            ),
            child: Row(
              children: [
                for (var i = 0; i < tabs.length; i++)
                  Expanded(
                    child: _NavItem(
                      icon: tabs[i].$2,
                      activeIcon: tabs[i].$3,
                      label: tabs[i].$4,
                      selected: i == index,
                      badge: tabs[i].$1 == '/chats' ? unread : 0,
                      onTap: () {
                        if (i == index) return;
                        TabNav.dir = i > index ? 1 : -1;
                        context.go(tabs[i].$1);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final int badge;
  final VoidCallback onTap;
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.orange.withOpacity(0.16)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
        ),
        alignment: Alignment.center,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.12 : 1.0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: Icon(selected ? activeIcon : icon,
                  size: 26,
                  color: selected ? AppColors.orange : c.textSecondary),
            ),
            if (badge > 0)
              Positioned(
                top: -6,
                right: -12,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18),
                  height: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: c.surface, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    badge > 9 ? '9+' : '$badge',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        height: 1),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
