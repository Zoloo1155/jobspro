import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/inputs.dart';
import '../../models/job.dart';
import '../../repositories/chat_repository.dart';
import '../../repositories/jobs_repository.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _icon(String t) => switch (t) {
        'job_match' => Icons.work_outline,
        'application_accepted' => Icons.check_circle_outline,
        'application_new' => Icons.person_add_alt_1_outlined,
        'application_status' => Icons.assignment_turned_in_outlined,
        'profile_viewed' => Icons.star_outline,
        'reminder' => Icons.alarm,
        'message' => Icons.chat_bubble_outline,
        _ => Icons.notifications_none,
      };

  Future<void> _open(BuildContext context, WidgetRef ref, Map<String, dynamic> n) async {
    await ref.read(jobsRepoProvider).markNotificationRead(n['id']);
    ref.invalidate(notificationsProvider);
    ref.invalidate(conversationsProvider);
    final data = (n['data'] as Map?) ?? const {};
    if (!context.mounted) return;

    if (n['type'] == 'message' && data['conversation_id'] != null) {
      context.push('/chat/${data['conversation_id']}', extra: ChatArgs(title: '${data['sender_name'] ?? n['title'] ?? 'Чат'}', avatar: data['avatar'], otherId: '${data['sender_id'] ?? ''}'));
    } else if (data['job_id'] != null) {
      context.push('/job/${data['job_id']}');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final items = ref.watch(notificationsProvider);
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop()), title: const Text('Мэдэгдэл')),
      body: items.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.orange)),
        error: (e, _) => StateMessage(icon: Icons.error_outline, title: 'Ачаалж чадсангүй', subtitle: '$e'),
        data: (list) => list.isEmpty
            ? const StateMessage(icon: Icons.notifications_none, title: 'Мэдэгдэл алга', subtitle: 'Та бүх зүйлтэй танилцсан байна.')
            : RefreshIndicator(
                onRefresh: () async => ref.refresh(notificationsProvider.future),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final n = list[i];
                    final unread = n['read'] != true;
                    final avatar = ((n['data'] as Map?)?['avatar']) as String?;
                    return GestureDetector(
                      onTap: () => _open(context, ref, n),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: unread ? AppColors.orange.withOpacity(0.5) : c.border)),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          if (n['type'] == 'message' && avatar != null)
                            CircleAvatar(radius: 16, backgroundImage: NetworkImage(avatar))
                          else
                            CircleAvatar(radius: 16, backgroundColor: AppColors.orange.withOpacity(0.15), child: Icon(_icon(n['type']), size: 16, color: AppColors.orange)),
                          const SizedBox(width: 10),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(n['title'], style: TextStyle(fontWeight: unread ? FontWeight.w700 : FontWeight.w600, fontSize: 13)),
                            if (n['body'] != null) Padding(padding: const EdgeInsets.only(top: 3), child: Text(n['body'], maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: c.textSecondary, fontSize: 11))),
                          ])),
                          const SizedBox(width: 6),
                          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            Text(timeAgo(DateTime.parse(n['created_at'])), style: TextStyle(color: c.textSecondary, fontSize: 10)),
                            if (unread) Container(margin: const EdgeInsets.only(top: 6), width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.orange, shape: BoxShape.circle)),
                          ]),
                        ]),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
