import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/inputs.dart';
import '../../repositories/jobs_repository.dart';

final _faqProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) => ref.watch(jobsRepoProvider).faqs());

class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final faqs = ref.watch(_faqProvider);
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop()), title: const Text('Тусламжийн төв')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Түгээмэл асуултууд', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(height: 10),
        faqs.when(
          loading: () => const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator(color: AppColors.orange))),
          error: (e, _) => StateMessage(icon: Icons.error_outline, title: 'Ачаалж чадсангүй', subtitle: '$e'),
          data: (list) => Column(children: [
            for (final f in list)
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.border)),
                  child: ExpansionTile(
                    title: Text(f['question'], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    expandedAlignment: Alignment.centerLeft,
                    children: [Text(f['answer'], style: TextStyle(color: c.textSecondary, fontSize: 12))],
                  ),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 20),
        Center(child: Column(children: [
          const CircleAvatar(radius: 22, backgroundColor: AppColors.orange, child: Icon(Icons.phone, color: Colors.white)),
          const SizedBox(height: 8),
          const Text('Танд тусламж хэрэгтэй хэвээр байна уу?', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700)),
          Text('Манай дэмжлэгийн баг танд туслахад бэлэн.', style: TextStyle(color: c.textSecondary, fontSize: 11)),
          const SizedBox(height: 12),
          SizedBox(width: 220, child: GradientButton(label: 'Холбогдох', onPressed: () => showSnack(context, 'support@jobspro.app'))),
        ])),
      ]),
    );
  }
}
