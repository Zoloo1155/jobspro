import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/header_widgets.dart';
import '../../core/widgets/inputs.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/jobs_repository.dart';
import 'job_cards.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _cat = 'Бүгд';

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final profile = ref.watch(profileProvider).valueOrNull;
    final jobs = ref.watch(suggestedJobsProvider);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async => ref.refresh(suggestedJobsProvider.future),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Row(children: [
            const ProfileAvatarButton(),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Одоогийн байршил', style: TextStyle(color: c.textSecondary, fontSize: 10)),
                Row(children: [
                  const Icon(Icons.location_on, size: 12, color: AppColors.orange),
                  const SizedBox(width: 2),
                  Flexible(child: Text(profile?.location?.isNotEmpty == true ? profile!.location! : 'Байршил тохируулах', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                ]),
              ]),
            ),
            const NotificationBell(),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: GestureDetector(
                onTap: () => context.push('/search'),
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: c.border)),
                  child: Row(children: [
                    Icon(Icons.search, size: 18, color: c.textSecondary),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Ажлын нэр, байгууллагаар хайх', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: c.textSecondary, fontSize: 13))),
                  ]),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => context.push('/search'),
              child: Container(
                width: 46, height: 46,
                decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.tune_rounded, color: Colors.white),
              ),
            ),
          ]),
          const SizedBox(height: 20),
          const SectionTitle('Танд санал болгох ажлууд'),
          const SizedBox(height: 12),
          jobs.when(
            loading: () => const SizedBox(height: 160, child: Center(child: CircularProgressIndicator(color: AppColors.orange))),
            error: (e, _) => StateMessage(icon: Icons.error_outline, title: 'Ажлуудыг ачаалж чадсангүй', subtitle: '$e'),
            data: (list) {
              final keyword = kHomeCategories[_cat] ?? '';
              final filtered = keyword.isEmpty ? list : list.where((j) => '${j.category ?? ''} '.toLowerCase().contains(keyword)).toList();
              if (list.isEmpty) return const StateMessage(icon: Icons.work_off_outlined, title: 'Ажлын зар алга байна', subtitle: 'Шинэ ажлууд энд харагдана.');
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(height: 170, child: ListView(scrollDirection: Axis.horizontal, children: list.take(6).map((j) => FeaturedJobCard(job: j)).toList())),
                const SizedBox(height: 16),
                SizedBox(
                  height: 36,
                  child: ListView(scrollDirection: Axis.horizontal, children: [
                    for (final cat in kHomeCategories.keys)
                      Padding(padding: const EdgeInsets.only(right: 8), child: SelectChip(label: cat, selected: _cat == cat, onTap: () => setState(() => _cat = cat))),
                  ]),
                ),
                const SizedBox(height: 14),
                if (filtered.isEmpty) const StateMessage(icon: Icons.search_off, title: 'Энэ ангилалд ажил алга'),
                for (final j in filtered) JobListCard(job: j, onChanged: () => ref.invalidate(suggestedJobsProvider)),
              ]);
            },
          ),
        ]),
      ),
    );
  }
}
