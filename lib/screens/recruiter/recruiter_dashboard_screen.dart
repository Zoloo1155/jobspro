import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/header_widgets.dart';
import '../../core/widgets/inputs.dart';
import '../../models/job.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/jobs_repository.dart';

class RecruiterDashboardScreen extends ConsumerWidget {
  const RecruiterDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final profile = ref.watch(profileProvider).valueOrNull;
    final stats = ref.watch(recruiterStatsProvider);
    final jobs = ref.watch(myJobsProvider('active'));

    Widget tile(IconData icon, Color color, String value, String label) => Expanded(
          child: Container(
            margin: const EdgeInsets.all(5),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)), child: Icon(icon, size: 14, color: Colors.white)),
              const SizedBox(height: 10),
              Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              Text(label, style: TextStyle(color: c.textSecondary, fontSize: 11)),
            ]),
          ),
        );

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(recruiterStatsProvider);
          ref.invalidate(myJobsProvider('active'));
        },
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Row(children: [
            const ProfileAvatarButton(),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Тавтай морил', style: TextStyle(color: c.textSecondary, fontSize: 10)),
                Text(profile?.fullName ?? 'Ажил олгогч', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
              ]),
            ),
            const NotificationBell(),
          ]),
          const SizedBox(height: 10),
          stats.when(
            loading: () => const SizedBox(height: 180, child: Center(child: CircularProgressIndicator(color: AppColors.orange))),
            error: (e, _) => StateMessage(icon: Icons.error_outline, title: 'Статистикийг ачаалж чадсангүй', subtitle: '$e'),
            data: (s) => Column(children: [
              Row(children: [tile(Icons.bar_chart, AppColors.green, '${s['active']}', 'Идэвхтэй ажил'), tile(Icons.work, AppColors.amber, '${s['total']}', 'Нийт ажил')]),
              Row(children: [tile(Icons.star, AppColors.amber, '${s['rating']}', 'Дундаж үнэлгээ'), tile(Icons.hourglass_bottom, AppColors.amber, '${s['vacancy']}', 'Үлдсэн орон тоо')]),
            ]),
          ),
          const SizedBox(height: 10),
          GradientButton(label: 'Шинэ ажил нийтлэх', onPressed: () => context.push('/r/add-job').then((_) {
            ref.invalidate(recruiterStatsProvider);
            ref.invalidate(myJobsProvider);
          })),
          const SizedBox(height: 22),
          SectionTitle('Идэвхтэй ажлууд', action: 'Бүгдийг харах', onAction: () => context.go('/r/jobs')),
          const SizedBox(height: 10),
          jobs.when(
            loading: () => const SizedBox(),
            error: (e, _) => Text('$e'),
            data: (list) => list.isEmpty
                ? const StateMessage(icon: Icons.work_outline, title: 'Идэвхтэй ажил алга', subtitle: 'Анхны ажлын зараа нийтэлж өргөдөл хүлээн аваарай.')
                : Column(children: [for (final j in list.take(5)) RecruiterJobCard(job: j)]),
          ),
        ]),
      ),
    );
  }
}

class RecruiterJobCard extends StatelessWidget {
  final Job job;
  const RecruiterJobCard({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final filled = job.status == 'filled';
    return GestureDetector(
      onTap: () => context.push('/r/job/${job.id}', extra: job),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('${job.company} • ${timeAgo(job.createdAt)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: c.textSecondary, fontSize: 11))),
            if (filled)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: AppColors.green.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                child: const Text('Дүүрсэн', style: TextStyle(color: AppColors.green, fontSize: 10, fontWeight: FontWeight.w600)),
              ),
          ]),
          const SizedBox(height: 4),
          Text(job.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 8),
          Row(children: [
            TagChip(L.workMode(job.workMode)),
            TagChip(L.jobType(job.jobType)),
            if (job.categoryText.isNotEmpty) Flexible(child: TagChip(job.categoryText)),
          ]),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('${job.applicationCount} өргөдөл • ${job.positions} хүн авна', style: TextStyle(color: c.textSecondary, fontSize: 11)),
            Text(job.salaryText, style: const TextStyle(color: AppColors.orange, fontWeight: FontWeight.w700, fontSize: 13)),
          ]),
        ]),
      ),
    );
  }
}
