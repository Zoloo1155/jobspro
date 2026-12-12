import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/header_widgets.dart';
import '../../core/widgets/inputs.dart';
import '../../models/job.dart';
import '../../repositories/chat_repository.dart';
import '../../repositories/jobs_repository.dart';
import '../review_dialog.dart';

final myApplicationsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) => ref.watch(jobsRepoProvider).myApplications());

/// Seeker "Миний өргөдөл" tab. When matched, the seeker can message and rate the employer.
class MyApplicationsScreen extends ConsumerWidget {
  const MyApplicationsScreen({super.key});

  Color _color(String s) => switch (s) {
        'matched' || 'accepted' => AppColors.green,
        'rejected' => AppColors.red,
        'shortlisted' || 'interview' => AppColors.amber,
        _ => AppColors.orange,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final apps = ref.watch(myApplicationsProvider);
    return SafeArea(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const TabHeader('Миний өргөдлүүд'),
        Expanded(
          child: apps.when(
            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.orange)),
            error: (e, _) => StateMessage(icon: Icons.error_outline, title: 'Ачаалж чадсангүй', subtitle: '$e'),
            data: (list) => list.isEmpty
                ? const StateMessage(icon: Icons.assignment_outlined, title: 'Өргөдөл алга', subtitle: 'Таны өгсөн өргөдлүүд энд харагдана.')
                : RefreshIndicator(
                    onRefresh: () async => ref.refresh(myApplicationsProvider.future),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final a = list[i];
                        final job = a['jobs'] as Map? ?? {};
                        final status = a['status'] as String;
                        final matched = status == 'matched';
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: matched ? AppColors.green.withOpacity(0.5) : c.border)),
                          child: Column(children: [
                            Row(children: [
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(job['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                                Text('${job['company'] ?? ''} • ${timeAgo(DateTime.parse(a['created_at']))}', style: TextStyle(color: c.textSecondary, fontSize: 11)),
                              ])),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: _color(status).withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                                child: Text(L.status(status), style: TextStyle(color: _color(status), fontSize: 11, fontWeight: FontWeight.w600)),
                              ),
                            ]),
                            if (matched) ...[
                              const SizedBox(height: 10),
                              Row(children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => openChatWith(context, ref, otherId: job['recruiter_id'], fallbackTitle: job['company'] ?? 'Чат'),
                                    icon: const Icon(Icons.chat_bubble_outline, size: 16),
                                    label: const Text('Зурвас бичих', style: TextStyle(fontSize: 12)),
                                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.orange, side: const BorderSide(color: AppColors.orange)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => showReviewDialog(context, ref.read(jobsRepoProvider), jobId: a['job_id'], revieweeId: job['recruiter_id'], name: job['company'] ?? 'ажил олгогч'),
                                    icon: const Icon(Icons.star_border_rounded, size: 16),
                                    label: const Text('Үнэлгээ өгөх', style: TextStyle(fontSize: 12)),
                                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.orange, side: const BorderSide(color: AppColors.orange)),
                                  ),
                                ),
                              ]),
                            ],
                          ]),
                        );
                      },
                    ),
                  ),
          ),
        ),
      ]),
    );
  }
}
