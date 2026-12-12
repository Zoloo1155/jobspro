import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/inputs.dart';
import '../../repositories/jobs_repository.dart';

final _notifSettingsProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) => ref.watch(jobsRepoProvider).notificationSettings());

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  static const _job = [
    ('job_alerts', 'Ажлын сэрэмжлүүлэг', 'Шинэ ажлын боломжийн талаар мэдэгдэл авах'),
    ('application_status', 'Өргөдлийн төлөв', 'Таны өргөдлийн шинэчлэлтүүд'),
    ('application_reminders', 'Өргөдлийн сануулга', 'Хүлээгдэж буй өргөдлийн сануулга'),
  ];
  static const _other = [
    ('profile_account', 'Профайл ба бүртгэл', 'Бүртгэл, профайлын өөрчлөлтүүд'),
    ('achievements', 'Амжилт ба шагнал', 'Тэмдэг, шагналуудыг нээх'),
    ('daily_login', 'Өдөр бүрийн сануулга', 'Апп-аа шалгахыг өдөр бүр сануулна'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(_notifSettingsProvider);
    Widget section(String title, List<(String, String, String)> items, Map<String, dynamic> s) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
          for (final i in items)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.orange,
              title: Text(i.$2, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text(i.$3, style: TextStyle(color: context.c.textSecondary, fontSize: 11)),
              value: s[i.$1] == true,
              onChanged: (v) async {
                await ref.read(jobsRepoProvider).updateNotificationSetting(i.$1, v);
                ref.invalidate(_notifSettingsProvider);
              },
            ),
        ]);

    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop()), title: const Text('Мэдэгдлийн тохиргоо')),
      body: settings.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.orange)),
        error: (e, _) => StateMessage(icon: Icons.error_outline, title: 'Ачаалж чадсангүй', subtitle: '$e'),
        data: (s) => ListView(padding: const EdgeInsets.all(16), children: [
          section('Ажлын мэдэгдэл', _job, s),
          section('Бусад мэдэгдэл', _other, s),
        ]),
      ),
    );
  }
}
