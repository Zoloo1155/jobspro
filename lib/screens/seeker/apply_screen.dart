import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/inputs.dart';
import '../../repositories/jobs_repository.dart';

/// Apply form. The recruiter's screening questions (job_questions table) are rendered dynamically.
class ApplyScreen extends ConsumerStatefulWidget {
  final String jobId;
  const ApplyScreen({super.key, required this.jobId});
  @override
  ConsumerState<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends ConsumerState<ApplyScreen> {
  final _desc = TextEditingController();
  final _answers = <String, dynamic>{};
  List<Map<String, dynamic>> _questions = [];
  bool _loading = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    ref.read(jobsRepoProvider).jobQuestions(widget.jobId).then((q) {
      if (mounted) setState(() { _questions = q; _loading = false; });
    }).catchError((_) {
      if (mounted) setState(() => _loading = false);
    });
  }

  Future<void> _submit() async {
    for (final q in _questions) {
      if (q['required'] == true && (_answers[q['id']] == null || '${_answers[q['id']]}'.isEmpty)) {
        showSnack(context, 'Дараах асуултад хариулна уу: ${q['question']}', error: true);
        return;
      }
    }
    setState(() => _submitting = true);
    try {
      await ref.read(jobsRepoProvider).apply(widget.jobId, _answers, _desc.text.trim());
      if (mounted) context.go('/result/applied');
    } catch (e) {
      final msg = '$e'.contains('duplicate') ? 'Та энэ ажилд аль хэдийн өргөдөл өгсөн байна' : 'Илгээж чадсангүй: $e';
      if (mounted) showSnack(context, msg, error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final job = ref.watch(jobProvider(widget.jobId)).valueOrNull;
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop()), title: const Text('Өргөдөл өгөх')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.orange))
          : Column(children: [
              Expanded(
                child: ListView(padding: const EdgeInsets.all(16), children: [
                  Text('Өргөдөл өгч буй ажил', style: TextStyle(color: context.c.textSecondary, fontSize: 11)),
                  Text(job?.title ?? '', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 18),
                  for (final q in _questions) ...[_question(q), const SizedBox(height: 18)],
                  const Text('Тайлбар бичих', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  AppTextField(controller: _desc, hint: 'Өөрийн туршлага, энэ ажилд яагаад сонирхож буйгаа бичнэ үү...', maxLines: 5),
                ]),
              ),
              SafeArea(
                child: Padding(padding: const EdgeInsets.all(16), child: GradientButton(label: 'Илгээх', loading: _submitting, onPressed: _submit)),
              ),
            ]),
    );
  }

  Widget _question(Map<String, dynamic> q) {
    final id = q['id'] as String;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${q['question']}${q['required'] == true ? ' *' : ''}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      const SizedBox(height: 8),
      if (q['response_type'] == 'yes_no')
        Row(children: [
          for (final v in const {'Тийм': 'Тийм', 'Үгүй': 'Үгүй'}.keys)
            Expanded(
              child: RadioListTile<String>(
                dense: true, contentPadding: EdgeInsets.zero, activeColor: AppColors.orange,
                title: Text(v, style: const TextStyle(fontSize: 13)),
                value: v, groupValue: _answers[id] as String?,
                onChanged: (x) => setState(() => _answers[id] = x),
              ),
            ),
        ])
      else
        AppTextField(hint: 'Таны хариулт', onChanged: (v) => _answers[id] = v),
    ]);
  }
}
