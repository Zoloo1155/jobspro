import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../core/constants.dart';
import '../../core/labels.dart';
import '../../core/money.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/inputs.dart';
import '../../core/widgets/map_widgets.dart';
import '../../repositories/jobs_repository.dart';

/// Two-step "Ажил нэмэх": details (category, people needed, salary, map) -> description + screening questions -> post.
class AddJobScreen extends ConsumerStatefulWidget {
  const AddJobScreen({super.key});
  @override
  ConsumerState<AddJobScreen> createState() => _AddJobScreenState();
}

class _AddJobScreenState extends ConsumerState<AddJobScreen> {
  int _step = 0;
  bool _saving = false;

  final _title = TextEditingController();
  final _company = TextEditingController();
  final _from = TextEditingController();
  final _to = TextEditingController();
  final _address = TextEditingController();
  final _desc = TextEditingController();
  final _customCategory = TextEditingController();
  String _type = 'Part-Time';
  String _mode = 'Remote';
  String? _category;
  int _positions = 1;
  LatLng? _pos;
  final _questions = <Map<String, dynamic>>[];

  bool get _isOther => _category == kOtherCategory;

  Future<void> _pickOnMap() async {
    final p = await Navigator.push<LatLng>(context, MaterialPageRoute(builder: (_) => LocationPickerScreen(initial: _pos)));
    if (p != null) setState(() => _pos = p);
  }

  void _next() {
    if (_title.text.trim().isEmpty || _company.text.trim().isEmpty) {
      showSnack(context, 'Ажлын нэр болон байгууллагын нэр шаардлагатай', error: true);
      return;
    }
    if (_isOther && _customCategory.text.trim().isEmpty) {
      showSnack(context, 'Ангиллаа бичнэ үү', error: true);
      return;
    }
    final from = parseMoney(_from.text);
    final to = parseMoney(_to.text);
    if (from != null && to != null && to < from) {
      showSnack(context, 'Цалингийн дээд хязгаар доод хязгаараас бага байж болохгүй', error: true);
      return;
    }
    if (_mode != 'Remote' && _pos == null) {
      showSnack(context, 'Газрын зураг дээр ажлын байршлыг заана уу', error: true);
      return;
    }
    setState(() => _step = 1);
  }

  Future<void> _addQuestion() async {
    final q = TextEditingController();
    String type = 'yes_no';
    bool required = false;
    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: context.c.surface,
          title: const Text('Өөрийн асуулт'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: q, decoration: const InputDecoration(hintText: 'Шаардлагатай бол нүүж ажиллах уу?')),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: type,
              items: const [DropdownMenuItem(value: 'yes_no', child: Text('Тийм / Үгүй')), DropdownMenuItem(value: 'text', child: Text('Бичвэр хариулт'))],
              onChanged: (v) => setD(() => type = v!),
            ),
            CheckboxListTile(contentPadding: EdgeInsets.zero, value: required, activeColor: AppColors.orange, title: const Text('Заавал хариулах', style: TextStyle(fontSize: 13)), onChanged: (v) => setD(() => required = v!)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Цуцлах')),
            TextButton(
              onPressed: () {
                if (q.text.trim().isNotEmpty) setState(() => _questions.add({'question': q.text.trim(), 'response_type': type, 'required': required}));
                Navigator.pop(ctx);
              },
              child: const Text('Асуулт хадгалах'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _post() async {
    setState(() => _saving = true);
    try {
      final address = _address.text.trim();
      await ref.read(jobsRepoProvider).createJob({
        'title': _title.text.trim(),
        'company': _company.text.trim(),
        'job_type': _type,
        'work_mode': _mode,
        'location': address.isEmpty ? null : address,
        'address': address.isEmpty ? null : address,
        'lat': _pos?.latitude,
        'lng': _pos?.longitude,
        // "Бусад" -> the recruiter's own typed category is saved
        'category': _category,
        'category_other': _isOther ? _customCategory.text.trim() : null,
        'positions': _positions,
        'salary_from': parseMoney(_from.text),
        'salary_to': parseMoney(_to.text),
        'description': _desc.text.trim(),
        'tags': <String>[],
        'status': 'active',
      }, _questions);
      if (mounted) context.go('/result/job-posted');
    } catch (e) {
      if (mounted) showSnack(context, 'Зар нийтэлж чадсангүй: $e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _label(String t) => Padding(padding: const EdgeInsets.only(top: 14, bottom: 6), child: Text(t, style: TextStyle(color: context.c.textSecondary, fontSize: 11)));

  Widget _stepper(AppPalette c) => Row(children: [
        _round(c, Icons.remove, _positions > 1 ? () => setState(() => _positions--) : null),
        Container(width: 70, alignment: Alignment.center, child: Text('$_positions', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
        _round(c, Icons.add, _positions < 999 ? () => setState(() => _positions++) : null),
        const SizedBox(width: 12),
        Expanded(child: Text('Match хийсэн хүний тоо энэ тоонд хүрмэгц зар автоматаар хаагдана.', style: TextStyle(color: c.textSecondary, fontSize: 11))),
      ]);

  Widget _round(AppPalette c, IconData i, VoidCallback? onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: c.border)),
          child: Icon(i, size: 18, color: onTap == null ? c.textSecondary : AppColors.orange),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => _step == 1 ? setState(() => _step = 0) : context.pop()),
        title: Text(_step == 0 ? 'Ажил нэмэх' : 'Ажлын тодорхойлолт'),
      ),
      body: Column(children: [
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: _step == 0
              ? [
                  _label('Ажлын нэр'), AppTextField(controller: _title, hint: 'Жишээ: Харилцагчийн үйлчилгээний ажилтан', icon: Icons.badge_outlined),
                  _label('Байгууллагын нэр'), AppTextField(controller: _company, hint: 'Байгууллагын нэр', icon: Icons.business_outlined),
                  _label('Ажлын төрөл'),
                  DropdownButtonFormField<String>(value: _type, items: L.items(L.jobTypes), onChanged: (v) => setState(() => _type = v!)),
                  _label('Ангилал'),
                  DropdownButtonFormField<String>(
                    value: _category,
                    isExpanded: true,
                    hint: const Text('Ангилал сонгох'),
                    items: L.items(L.categories),
                    onChanged: (v) => setState(() => _category = v),
                  ),
                  if (_isOther) ...[
                    const SizedBox(height: 10),
                    AppTextField(controller: _customCategory, hint: 'Ангиллаа бичнэ үү (жишээ: Барилга, Боловсрол)', icon: Icons.edit_outlined),
                  ],
                  _label('Хэдэн хүн авах вэ?'),
                  _stepper(c),
                  _label('Цалингийн хязгаар (₮)'),
                  Row(children: [
                    Expanded(child: AppTextField(controller: _from, hint: 'Доод: 10,000', keyboard: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly, ThousandsFormatter()])),
                    const SizedBox(width: 10),
                    Expanded(child: AppTextField(controller: _to, hint: 'Дээд: 50,000', keyboard: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly, ThousandsFormatter()])),
                  ]),
                  _label('Ажиллах хэлбэр'),
                  DropdownButtonFormField<String>(value: _mode, items: L.items(L.workModes), onChanged: (v) => setState(() => _mode = v!)),
                  const SizedBox(height: 12),
                  AppTextField(controller: _address, hint: 'Хаяг (жишээ: Сүхбаатар дүүрэг, 1-р хороо)', icon: Icons.place_outlined),
                  const SizedBox(height: 10),
                  if (_pos != null) ...[
                    JobMapPreview(lat: _pos!.latitude, lng: _pos!.longitude, height: 150),
                    const SizedBox(height: 8),
                  ],
                  OutlineOrangeButton(label: _pos == null ? 'Газрын зураг дээр байршил заах' : 'Байршлыг өөрчлөх', onPressed: _pickOnMap),
                ]
              : [
                  const Text('Ажлын тодорхойлолт', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  AppTextField(controller: _desc, hint: 'Ажлын үүрэг, шаардлага, давуу талуудыг тайлбарлана уу...', maxLines: 6),
                  const SizedBox(height: 20),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Шалгах асуултууд нэмэх', style: TextStyle(fontWeight: FontWeight.w700)),
                    IconButton(icon: const Icon(Icons.add_circle, color: AppColors.orange), onPressed: _addQuestion),
                  ]),
                  for (var i = 0; i < _questions.length; i++)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.border)),
                      child: Row(children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(_questions[i]['question'], style: const TextStyle(fontSize: 13)),
                          Text('${_questions[i]['required'] == true ? 'Заавал' : 'Заавал биш'} • ${_questions[i]['response_type'] == 'yes_no' ? 'Тийм/Үгүй' : 'Бичвэр хариулт'}', style: TextStyle(color: c.textSecondary, fontSize: 10)),
                        ])),
                        IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.red, size: 18), onPressed: () => setState(() => _questions.removeAt(i))),
                      ]),
                    ),
                ]),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _step == 0
                ? GradientButton(label: 'Дараах', onPressed: _next)
                : GradientButton(label: 'Ажлын зар нийтлэх', loading: _saving, onPressed: _post),
          ),
        ),
      ]),
    );
  }
}
