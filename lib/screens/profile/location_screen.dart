import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/inputs.dart';
import '../../repositories/auth_repository.dart';

class LocationScreen extends ConsumerStatefulWidget {
  const LocationScreen({super.key});
  @override
  ConsumerState<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends ConsumerState<LocationScreen> {
  final _ctrl = TextEditingController();

  Future<void> _save(String value) async {
    if (value.trim().isEmpty) return;
    await ref.read(authRepoProvider).updateProfile({'location': value.trim()});
    ref.invalidate(profileProvider);
    if (mounted) showSnack(context, 'Байршил шинэчлэгдлээ');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final current = ref.watch(profileProvider).valueOrNull?.location;
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop()), title: const Text('Байршлын тохиргоо')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.border)),
          child: Row(children: [
            const Icon(Icons.location_on, color: AppColors.orange),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(current?.isNotEmpty == true ? current! : 'Тохируулаагүй', style: const TextStyle(fontWeight: FontWeight.w600)),
              Text('Одоогийн байршил', style: TextStyle(color: c.textSecondary, fontSize: 11)),
            ])),
          ]),
        ),
        const SizedBox(height: 18),
        const Text('Байршил нэмэх', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        AppTextField(controller: _ctrl, hint: 'Шинэ байршил оруулах', icon: Icons.add_location_alt_outlined),
        const SizedBox(height: 12),
        GradientButton(label: 'Байршил хадгалах', onPressed: () => _save(_ctrl.text)),
      ]),
    );
  }
}
