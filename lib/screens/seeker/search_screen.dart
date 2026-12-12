import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants.dart';
import '../../core/labels.dart';
import '../../core/money.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/inputs.dart';
import '../../repositories/jobs_repository.dart';
import 'job_cards.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _ctrl = TextEditingController(text: ref.read(jobFilterProvider).query);
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  // Search while typing: job name, organization name or category.
  void _onChanged(String v) {
    setState(() {}); // shows / hides the clear button
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      ref.read(jobFilterProvider.notifier).state = ref.read(jobFilterProvider).copyWith(query: v.trim());
    });
  }

  void _openFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.c.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => const _FilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final results = ref.watch(searchResultsProvider);
    final filter = ref.watch(jobFilterProvider);
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop()), title: const Text('Хайх')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(children: [
          TextField(
            controller: _ctrl,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: _onChanged,
            onSubmitted: (v) => ref.read(jobFilterProvider.notifier).state = filter.copyWith(query: v.trim()),
            decoration: InputDecoration(
              hintText: 'Ажлын нэр эсвэл байгууллагаар хайх',
              prefixIcon: const Icon(Icons.search, size: 18),
              suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
                if (_ctrl.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () {
                      _ctrl.clear();
                      ref.read(jobFilterProvider.notifier).state = filter.copyWith(query: '');
                      setState(() {});
                    },
                  ),
                IconButton(icon: const Icon(Icons.tune_rounded, size: 18), onPressed: _openFilters),
              ]),
            ),
          ),
          const SizedBox(height: 10),
          if (filter.category != null || filter.jobType != null)
            SizedBox(
              height: 34,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                if (filter.category != null) _active(L.category(filter.category), () => ref.read(jobFilterProvider.notifier).state = filter.copyWith(clearCategory: true)),
                if (filter.jobType != null) _active(L.jobType(filter.jobType), () => ref.read(jobFilterProvider.notifier).state = filter.copyWith(clearType: true)),
              ]),
            ),
          Expanded(
            child: results.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.orange)),
              error: (e, _) => StateMessage(icon: Icons.error_outline, title: 'Хайлт амжилтгүй боллоо', subtitle: '$e'),
              data: (list) => list.isEmpty
                  ? const StateMessage(icon: Icons.search_off, title: 'Үр дүн олдсонгүй', subtitle: 'Өөр түлхүүр үг эсвэл шүүлтүүр туршаад үзээрэй.')
                  : ListView(children: [
                      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('Үр дүн (${list.length})', style: TextStyle(color: c.textSecondary, fontSize: 12))),
                      for (final j in list) JobListCard(job: j, onChanged: () => ref.invalidate(searchResultsProvider)),
                    ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _active(String label, VoidCallback onRemove) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: InputChip(label: Text(label, style: const TextStyle(fontSize: 11)), onDeleted: onRemove, backgroundColor: AppColors.orange.withOpacity(0.15)),
      );
}

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet();
  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late JobFilter _f = ref.read(jobFilterProvider);
  double _salary = 0;

  @override
  void initState() {
    super.initState();
    _salary = (_f.minSalary ?? 0).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Шүүлтүүр', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            TextButton(onPressed: () => setState(() { _f = JobFilter(query: _f.query); _salary = 0; }), child: const Text('Цэвэрлэх')),
          ]),
          const SizedBox(height: 8),
          const Text('Ангилал', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final cat in kCategories)
              SelectChip(label: L.category(cat), selected: _f.category == cat, onTap: () => setState(() => _f = _f.category == cat ? _f.copyWith(clearCategory: true) : _f.copyWith(category: cat))),
          ]),
          const SizedBox(height: 16),
          const Text('Ажлын төрөл', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in L.jobTypes.entries)
              SelectChip(label: t.value, selected: _f.jobType == t.key, onTap: () => setState(() => _f = _f.jobType == t.key ? _f.copyWith(clearType: true) : _f.copyWith(jobType: t.key))),
          ]),
          const SizedBox(height: 16),
          Text('Доод цалин: ${formatMoney(_salary.round())}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          Slider(value: _salary, min: 0, max: 5000000, divisions: 50, activeColor: AppColors.orange, onChanged: (v) => setState(() => _salary = v)),
          const SizedBox(height: 8),
          GradientButton(
            label: 'Шүүлтүүр хэрэглэх',
            onPressed: () {
              ref.read(jobFilterProvider.notifier).state = _salary > 0 ? _f.copyWith(minSalary: _salary.round()) : JobFilter(query: _f.query, category: _f.category, jobType: _f.jobType);
              Navigator.pop(context);
            },
          ),
        ]),
      ),
    );
  }
}
