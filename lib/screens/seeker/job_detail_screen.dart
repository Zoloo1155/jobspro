import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/inputs.dart';
import '../../core/widgets/map_widgets.dart';
import '../../models/job.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/chat_repository.dart';
import '../../repositories/jobs_repository.dart';

class JobDetailScreen extends ConsumerWidget {
  final String jobId;
  const JobDetailScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final async = ref.watch(jobProvider(jobId));
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop()), title: const Text('Ажлын дэлгэрэнгүй')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.orange)),
        error: (e, _) => StateMessage(icon: Icons.error_outline, title: 'Ажлыг ачаалж чадсангүй', subtitle: '$e'),
        data: (job) {
          final employer = ref.watch(profileByIdProvider(job.recruiterId)).valueOrNull;
          return Column(children: [
            Expanded(
              child: ListView(padding: const EdgeInsets.all(16), children: [
                Row(children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(color: AppColors.orange.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                    alignment: Alignment.center,
                    child: Text(job.company.isNotEmpty ? job.company[0] : '?', style: const TextStyle(color: AppColors.orange, fontWeight: FontWeight.bold, fontSize: 18)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(job.company, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(timeAgo(job.createdAt), style: TextStyle(color: c.textSecondary, fontSize: 11)),
                  ])),
                  TagChip(L.jobType(job.jobType)),
                ]),
                const SizedBox(height: 14),
                Text(job.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(runSpacing: 6, children: [
                  if (job.workMode != null) TagChip(L.workMode(job.workMode)),
                  if (job.categoryText.isNotEmpty) TagChip(job.categoryText),
                ]),
                const SizedBox(height: 18),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _stat(c, 'Өргөдөл', '${job.applicationCount}'),
                  _stat(c, 'Цалин', job.salaryText),
                  _stat(c, 'Авах хүн', '${job.positions} хүн'),
                  _stat(c, 'Эцсийн хугацаа', job.deadline != null ? '${job.deadline!.year}.${job.deadline!.month}.${job.deadline!.day}' : '-'),
                ]),
                const SizedBox(height: 18),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => openChatWith(context, ref, otherId: job.recruiterId, fallbackTitle: job.company),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.border)),
                    child: Row(children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: c.surfaceAlt,
                        backgroundImage: employer?.avatarUrl != null ? NetworkImage(employer!.avatarUrl!) : null,
                        child: employer?.avatarUrl == null ? const Icon(Icons.person, size: 18) : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(employer?.fullName ?? 'Ажил олгогч', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        Text('Энэ ажлын талаар зурвас бичих', style: TextStyle(color: c.textSecondary, fontSize: 11)),
                      ])),
                      const Icon(Icons.chat_bubble_outline, size: 18, color: AppColors.orange),
                    ]),
                  ),
                ),
                const SizedBox(height: 18),
                const Text('Ажлын тухай', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(job.description?.isNotEmpty == true ? job.description! : 'Тайлбар оруулаагүй байна.', style: TextStyle(color: c.textSecondary, height: 1.5, fontSize: 13)),
                if (job.hasLocation) ...[
                  const SizedBox(height: 20),
                  const Text('Байршил', style: TextStyle(fontWeight: FontWeight.w700)),
                  if (job.address?.isNotEmpty == true)
                    Padding(padding: const EdgeInsets.only(top: 4), child: Text(job.address!, style: TextStyle(color: c.textSecondary, fontSize: 12))),
                  const SizedBox(height: 10),
                  JobMapPreview(lat: job.lat!, lng: job.lng!),
                ],
              ]),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(children: [
                  Container(
                    decoration: BoxDecoration(border: Border.all(color: c.border), borderRadius: BorderRadius.circular(10)),
                    child: IconButton(
                      icon: Icon(job.saved ? Icons.favorite : Icons.favorite_border, color: AppColors.orange),
                      onPressed: () async {
                        await ref.read(jobsRepoProvider).toggleSave(job.id, !job.saved);
                        ref.invalidate(jobProvider(jobId));
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: GradientButton(label: 'Өргөдөл өгөх', onPressed: () => context.push('/job/${job.id}/apply'))),
                ]),
              ),
            ),
          ]);
        },
      ),
    );
  }

  Widget _stat(AppPalette c, String label, String value) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(color: c.textSecondary, fontSize: 10)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11)),
        ]),
      );
}
