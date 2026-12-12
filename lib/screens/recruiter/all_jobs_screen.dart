import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/header_widgets.dart';
import '../../core/widgets/inputs.dart';
import '../../repositories/jobs_repository.dart';
import 'recruiter_dashboard_screen.dart';

class AllJobsScreen extends ConsumerStatefulWidget {
  const AllJobsScreen({super.key});
  @override
  ConsumerState<AllJobsScreen> createState() => _AllJobsScreenState();
}

class _AllJobsScreenState extends ConsumerState<AllJobsScreen> {
  static const _tabs = [('Бүгд', null), ('Идэвхтэй', 'active'), ('Дүүрсэн', 'filled'), ('Хаагдсан', 'closed'), ('Ноорог', 'draft')];
  int _i = 0;
  String _query = '';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jobs = ref.watch(myJobsProvider(_tabs[_i].$2));
    return SafeArea(
      child: Column(children: [
        const TabHeader('Бүх ажил'),
        // Search by job name or organization name
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            controller: _search,
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Ажлын нэр, байгууллагын нэрээр хайх',
              prefixIcon: const Icon(Icons.search, size: 18),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () { _search.clear(); setState(() => _query = ''); }),
            ),
          ),
        ),
        SizedBox(
          height: 36,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _tabs.length,
            itemBuilder: (_, i) => Padding(padding: const EdgeInsets.only(right: 8), child: SelectChip(label: _tabs[i].$1, selected: _i == i, onTap: () => setState(() => _i = i))),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: jobs.when(
            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.orange)),
            error: (e, _) => StateMessage(icon: Icons.error_outline, title: 'Ажлуудыг ачаалж чадсангүй', subtitle: '$e'),
            data: (all) {
              final list = _query.isEmpty
                  ? all
                  : all.where((j) => j.title.toLowerCase().contains(_query) || j.company.toLowerCase().contains(_query) || j.categoryText.toLowerCase().contains(_query)).toList();
              if (list.isEmpty) {
                return StateMessage(icon: Icons.work_outline, title: _query.isEmpty ? 'Одоогоор юу ч алга' : 'Хайлтад тохирох ажил олдсонгүй');
              }
              return RefreshIndicator(
                onRefresh: () async => ref.refresh(myJobsProvider(_tabs[_i].$2).future),
                child: ListView(padding: const EdgeInsets.symmetric(horizontal: 16), children: [for (final j in list) RecruiterJobCard(job: j)]),
              );
            },
          ),
        ),
      ]),
    );
  }
}
