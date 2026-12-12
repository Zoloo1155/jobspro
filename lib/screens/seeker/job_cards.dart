import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/inputs.dart';
import '../../models/job.dart';
import '../../repositories/jobs_repository.dart';

/// Big orange card used in "Танд санал болгох ажлууд".
class FeaturedJobCard extends StatelessWidget {
  final Job job;
  const FeaturedJobCard({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/job/${job.id}'),
      child: Container(
        width: 270,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(gradient: AppColors.gradient, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            CircleAvatar(radius: 16, backgroundColor: Colors.white24, child: Text(job.company.isNotEmpty ? job.company[0] : '?', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(6)),
              child: Text(L.jobType(job.jobType), style: const TextStyle(color: Colors.white, fontSize: 10)),
            ),
          ]),
          const Spacer(),
          Text(job.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 2),
          Text('${job.company} • ${job.placeText}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Flexible(child: Text(job.salaryText, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(8)),
              child: const Text('Харах', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          ]),
        ]),
      ),
    );
  }
}

/// List card with bookmark.
class JobListCard extends ConsumerWidget {
  final Job job;
  final VoidCallback? onChanged;
  const JobListCard({super.key, required this.job, this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    return GestureDetector(
      onTap: () => context.push('/job/${job.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(color: c.surfaceAlt, borderRadius: BorderRadius.circular(10)),
              alignment: Alignment.center,
              child: Text(job.company.isNotEmpty ? job.company[0] : '?', style: const TextStyle(color: AppColors.orange, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(job.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                Text('${job.company} • ${timeAgo(job.createdAt)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: c.textSecondary, fontSize: 11)),
              ]),
            ),
            IconButton(
              icon: Icon(job.saved ? Icons.bookmark : Icons.bookmark_border, color: job.saved ? AppColors.orange : c.textSecondary, size: 20),
              onPressed: () async {
                await ref.read(jobsRepoProvider).toggleSave(job.id, !job.saved);
                onChanged?.call();
              },
            ),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            if (job.workMode != null) TagChip(L.workMode(job.workMode)),
            TagChip(L.jobType(job.jobType)),
            if (job.categoryText.isNotEmpty) Flexible(child: TagChip(job.categoryText)),
          ]),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(child: Text(job.placeText, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: c.textSecondary, fontSize: 11))),
            const SizedBox(width: 8),
            Text(job.salaryText, style: const TextStyle(color: AppColors.orange, fontWeight: FontWeight.w700, fontSize: 13)),
          ]),
        ]),
      ),
    );
  }
}
