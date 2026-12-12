import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/inputs.dart';
import '../../models/job.dart';
import '../../repositories/chat_repository.dart';
import '../../repositories/jobs_repository.dart';
import '../review_dialog.dart';

class ApplicantDetailScreen extends ConsumerStatefulWidget {
  final Applicant applicant;
  const ApplicantDetailScreen({super.key, required this.applicant});
  @override
  ConsumerState<ApplicantDetailScreen> createState() => _ApplicantDetailScreenState();
}

class _ApplicantDetailScreenState extends ConsumerState<ApplicantDetailScreen> {
  bool _reviewsTab = false;
  bool _busy = false;
  late String _status = widget.applicant.status;
  List<Map<String, dynamic>>? _reviewList;
  List<Map<String, dynamic>> _questions = [];

  bool get _matched => _status == 'matched';

  @override
  void initState() {
    super.initState();
    _loadReviews();
    ref.read(jobsRepoProvider).jobQuestions(widget.applicant.jobId).then((q) {
      if (mounted) setState(() => _questions = q);
    }).catchError((_) {});
  }

  void _loadReviews() {
    ref.read(jobsRepoProvider).reviewsFor(widget.applicant.profileId).then((r) {
      if (mounted) setState(() => _reviewList = r);
    }).catchError((_) {
      if (mounted) setState(() => _reviewList = []);
    });
  }

  void _refreshLists() {
    ref.invalidate(applicantsProvider(widget.applicant.jobId));
    ref.invalidate(myJobsProvider);
    ref.invalidate(recruiterStatsProvider);
  }

  Future<void> _shortlist() async {
    await ref.read(jobsRepoProvider).setApplicationStatus(widget.applicant.applicationId, 'shortlisted');
    setState(() => _status = 'shortlisted');
    _refreshLists();
    if (mounted) showSnack(context, 'Өргөдөл шалгарсан гэж тэмдэглэгдлээ');
  }

  Future<void> _match() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.c.surface,
        title: const Text('Match хийх үү?'),
        content: Text('${widget.applicant.name}-д мэдэгдэл очно. Хэрэгтэй бүх хүн Match болмогц энэ зар автоматаар хаагдаж, бусад хэрэглэгчид харагдахаа болино.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Цуцлах')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Match хийх', style: TextStyle(color: AppColors.orange))),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    try {
      await ref.read(jobsRepoProvider).setApplicationStatus(widget.applicant.applicationId, 'matched');
      setState(() => _status = 'matched');
      _refreshLists();
      if (mounted) showSnack(context, 'Match боллоо!');
    } on PostgrestException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } catch (e) {
      if (mounted) showSnack(context, '$e', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _review() async {
    final a = widget.applicant;
    final saved = await showReviewDialog(context, ref.read(jobsRepoProvider), jobId: a.jobId, revieweeId: a.profileId, name: a.name);
    if (saved) _loadReviews();
  }

  Widget _card(AppPalette c, {required Widget child}) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.border)),
        child: child,
      );

  Widget _stat(AppPalette c, IconData i, String l, String v) => _card(
        c,
        child: Row(children: [
          Icon(i, color: AppColors.orange, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(l, style: const TextStyle(fontSize: 13))),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      );

  Widget _info(AppPalette c, String l, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 80, child: Text(l, style: TextStyle(color: c.textSecondary, fontSize: 12))),
          Expanded(child: Text(v, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
        ]),
      );

  List<Widget> _applicationTab(AppPalette c) {
    final a = widget.applicant;
    String answerText(dynamic v) => (v == null || '$v'.isEmpty) ? '-' : '$v';
    return [
      const Text('Өргөдөл гаргагчийн хүсэлт', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      _card(c, child: Text(a.description?.isNotEmpty == true ? a.description! : 'Тайлбар бичээгүй.', style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.5))),
      if (_questions.isNotEmpty) ...[
        const SizedBox(height: 6),
        const Text('Шалгах асуултын хариулт', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        for (final q in _questions)
          _card(c, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(q['question'], style: TextStyle(color: c.textSecondary, fontSize: 11)),
            const SizedBox(height: 4),
            Text(answerText(a.answers[q['id']]), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ])),
      ],
      const SizedBox(height: 6),
      const Text('Мэдээлэл', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      _card(c, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _info(c, 'Төрөл', L.role(a.role)),
        if (a.role == 'Student') _info(c, 'Сургууль', a.university ?? '-'),
        _info(c, 'Утас', a.phone?.isNotEmpty == true ? a.phone! : '-'),
        _info(c, 'Ур чадвар', a.skills.isEmpty ? '-' : a.skills.join(', ')),
      ])),
    ];
  }

  List<Widget> _reviewsTabBody(AppPalette c) {
    if (_reviewList == null) return [const Center(child: CircularProgressIndicator(color: AppColors.orange))];
    if (_reviewList!.isEmpty) return [const StateMessage(icon: Icons.rate_review_outlined, title: 'Сэтгэгдэл алга')];
    return [
      for (final r in _reviewList!)
        _card(c, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(r['reviewer']?['full_name'] ?? 'Хэрэглэгч', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
            const Icon(Icons.star_rounded, size: 14, color: AppColors.amber),
            Text(' ${r['rating'] ?? ''}', style: const TextStyle(fontSize: 12)),
          ]),
          if ((r['comment'] ?? '').toString().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(r['comment'], style: TextStyle(color: c.textSecondary, fontSize: 12)),
          ],
        ])),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final a = widget.applicant;

    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop()), title: const Text('Өргөдөл гаргагч')),
      body: Column(children: [
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Center(child: CircleAvatar(radius: 40, backgroundColor: c.surfaceAlt, backgroundImage: a.avatar != null ? NetworkImage(a.avatar!) : null, child: a.avatar == null ? const Icon(Icons.person, size: 36) : null)),
            const SizedBox(height: 10),
            Center(child: Text(a.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
            Center(child: Text(a.role == 'Student' && a.university?.isNotEmpty == true ? 'Оюутан • ${a.university}' : L.role(a.role), textAlign: TextAlign.center, style: TextStyle(color: c.textSecondary, fontSize: 12))),
            if (_matched)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Center(child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.green.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                  child: const Text('Match болсон', style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w600, fontSize: 12)),
                )),
              ),
            const SizedBox(height: 18),
            _stat(c, Icons.star, 'Үнэлгээ', '${a.rating}'),
            _stat(c, Icons.work_outline, 'Нийт ажил', '${a.totalJobs}'),
            const SizedBox(height: 4),
            Row(children: [
              Expanded(child: SelectChip(label: 'Өргөдөл', selected: !_reviewsTab, onTap: () => setState(() => _reviewsTab = false))),
              const SizedBox(width: 8),
              Expanded(child: SelectChip(label: 'Сэтгэгдлүүд', selected: _reviewsTab, onTap: () => setState(() => _reviewsTab = true))),
            ]),
            const SizedBox(height: 14),
            ...(_reviewsTab ? _reviewsTabBody(c) : _applicationTab(c)),
          ]),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (_matched)
                GradientButton(label: 'Сэтгэгдэл бичих', onPressed: _review)
              else
                GradientButton(label: 'Match хийх', loading: _busy, onPressed: _match),
              const SizedBox(height: 10),
              Row(children: [
                if (!_matched) ...[
                  Expanded(child: OutlineOrangeButton(label: _status == 'shortlisted' ? 'Шалгарсан ✓' : 'Шалгах', onPressed: _status == 'shortlisted' ? null : _shortlist)),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: OutlineOrangeButton(
                    label: 'Зурвас',
                    onPressed: () => openChatWith(context, ref, otherId: a.profileId, fallbackTitle: a.name),
                  ),
                ),
              ]),
            ]),
          ),
        ),
      ]),
    );
  }
}
