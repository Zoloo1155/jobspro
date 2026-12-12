import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/inputs.dart';
import '../../models/job.dart';
import '../../repositories/jobs_repository.dart';
import '../review_dialog.dart';

class RecruiterJobDetailScreen extends ConsumerStatefulWidget {
  final Job job;
  const RecruiterJobDetailScreen({super.key, required this.job});
  @override
  ConsumerState<RecruiterJobDetailScreen> createState() => _RecruiterJobDetailScreenState();
}

class _RecruiterJobDetailScreenState extends ConsumerState<RecruiterJobDetailScreen> {
  bool _matchedTab = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final job = widget.job;
    final apps = ref.watch(applicantsProvider(job.id));

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.pop()),
        title: const Text('Ажлын дэлгэрэнгүй'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) async {
              final repo = ref.read(jobsRepoProvider);
              if (v == 'delete') {
                await repo.deleteJob(job.id);
              } else {
                await repo.setJobStatus(job.id, v);
              }
              ref.invalidate(myJobsProvider);
              ref.invalidate(recruiterStatsProvider);
              if (context.mounted) context.pop();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'closed', child: Text('Ажлыг хаах')),
              const PopupMenuItem(value: 'draft', child: Text('Ноорог руу шилжүүлэх')),
              const PopupMenuItem(value: 'delete', child: Text('Устгах', style: TextStyle(color: AppColors.red))),
            ],
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(gradient: AppColors.gradient, borderRadius: BorderRadius.circular(14)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${job.company} • ${timeAgo(job.createdAt)}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
            const SizedBox(height: 4),
            Text(job.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 8),
            Text('${L.workMode(job.workMode)} • ${L.jobType(job.jobType)} • ${job.salaryText}', style: const TextStyle(color: Colors.white, fontSize: 11)),
          ]),
        ),
        const SizedBox(height: 12),
        apps.when(
          loading: () => const Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator(color: AppColors.orange))),
          error: (e, _) => StateMessage(icon: Icons.error_outline, title: 'Өргөдлүүдийг ачаалж чадсангүй', subtitle: '$e'),
          data: (list) {
            final matched = list.where((a) => a.isMatched).toList();
            final pending = list.where((a) => !a.isMatched).toList();
            final filled = matched.length >= job.positions;
            final shown = _matchedTab ? matched : list;

            Widget stat(IconData i, String v, String l) => Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.border)),
                    child: Column(children: [Icon(i, color: AppColors.orange, size: 18), const SizedBox(height: 4), Text(v, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)), Text(l, textAlign: TextAlign.center, style: TextStyle(color: c.textSecondary, fontSize: 10))]),
                  ),
                );

            return Column(children: [
              Row(children: [
                stat(Icons.people_outline, '${pending.length}', 'Өргөдөл'),
                stat(Icons.handshake_outlined, '${matched.length}/${job.positions}', 'Match болсон'),
                stat(Icons.person_add_alt_1_outlined, '${job.positions}', 'Авах хүн'),
              ]),
              if (filled)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.green.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                  child: const Text('Бүх орон тоо дүүрсэн. Энэ зар бусад хэрэглэгчид харагдахгүй.', style: TextStyle(color: AppColors.green, fontSize: 12)),
                ),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: SelectChip(label: 'Өргөдлүүд', selected: !_matchedTab, onTap: () => setState(() => _matchedTab = false))),
                const SizedBox(width: 8),
                Expanded(child: SelectChip(label: 'Match болсон (${matched.length})', selected: _matchedTab, onTap: () => setState(() => _matchedTab = true))),
              ]),
              const SizedBox(height: 10),
              if (shown.isEmpty) StateMessage(icon: Icons.people_outline, title: _matchedTab ? 'Одоогоор Match болсон хүн алга' : 'Одоогоор өргөдөл алга'),
              for (final a in shown)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: a.isMatched ? AppColors.green.withOpacity(0.5) : c.border)),
                  child: Row(children: [
                    CircleAvatar(backgroundColor: c.surfaceAlt, backgroundImage: a.avatar != null ? NetworkImage(a.avatar!) : null, child: a.avatar == null ? const Icon(Icons.person) : null),
                    const SizedBox(width: 10),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(a.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(a.role == 'Student' && a.university?.isNotEmpty == true ? a.university! : L.role(a.role), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: c.textSecondary, fontSize: 11)),
                      Row(children: [
                        const Icon(Icons.star, size: 12, color: AppColors.amber),
                        Text(' ${a.rating}', style: const TextStyle(fontSize: 11)),
                        if (a.isMatched) const Text('  • Match болсон', style: TextStyle(fontSize: 11, color: AppColors.green)),
                      ]),
                    ])),
                    if (a.isMatched)
                      GestureDetector(
                        onTap: () => showReviewDialog(context, ref.read(jobsRepoProvider), jobId: job.id, revieweeId: a.profileId, name: a.name),
                        child: Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(border: Border.all(color: AppColors.orange), borderRadius: BorderRadius.circular(8)),
                          child: const Text('Үнэлгээ', style: TextStyle(color: AppColors.orange, fontSize: 11, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    GestureDetector(
                      onTap: () => context.push('/r/applicant', extra: a).then((_) => ref.invalidate(applicantsProvider(job.id))),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(8)),
                        child: const Text('Дэлгэрэнгүй', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ]),
                ),
            ]);
          },
        ),
      ]),
    );
  }
}
