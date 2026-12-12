import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/app_state.dart';
import '../../core/constants.dart';
import '../../core/labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/inputs.dart';
import '../../repositories/auth_repository.dart';

/// Job seeker: 3 steps (basic info -> skills -> work interests). Recruiter: 1 step (basic info).
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});
  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  int _step = 0;
  bool _saving = false;

  final _name = TextEditingController();
  final _phone = TextEditingController();
  String? _gender;
  String _role = 'Student';
  String _userType = 'seeker';
  String? _avatarUrl;
  String? _university;
  final _skills = <String>{};
  final _skillSearch = TextEditingController();
  final _location = TextEditingController();
  final _prefs = <String>{};

  bool get _isRecruiter => _userType == 'recruiter';
  int get _steps => _isRecruiter ? 1 : 3;

  @override
  void initState() {
    super.initState();
    _userType = ref.read(selectedUserTypeProvider) ?? 'seeker';
    // After an OAuth redirect the in-memory choice is gone -> use the one saved on the device.
    if (ref.read(selectedUserTypeProvider) == null) {
      SessionPrefs.role().then((r) {
        if (r != null && mounted) setState(() => _userType = r);
      });
    }
  }

  Future<void> _pickAvatar() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
    if (img == null) return;
    try {
      final bytes = await img.readAsBytes();
      final ext = img.name.contains('.') ? img.name.split('.').last : 'jpg';
      final url = await ref.read(authRepoProvider).uploadAvatar(bytes, ext);
      setState(() => _avatarUrl = url);
    } catch (e) {
      if (mounted) showSnack(context, 'Зураг оруулж чадсангүй: $e', error: true);
    }
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    try {
      await ref.read(authRepoProvider).updateProfile({
        'full_name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'gender': _gender,
        'role': _isRecruiter ? null : _role,
        'user_type': _userType,
        'university': (!_isRecruiter && _role == 'Student') ? _university : null,
        'avatar_url': _avatarUrl,
        'skills': _skills.toList(),
        'location': _location.text.trim(),
        'work_preferences': _prefs.toList(),
        'onboarded': true,
      });
      ref.read(selectedUserTypeProvider.notifier).state = _userType;
      ref.invalidate(profileProvider);
      if (mounted) context.go(_isRecruiter ? '/r/dashboard' : '/result/prefs');
    } catch (e) {
      if (mounted) showSnack(context, 'Хадгалж чадсангүй: $e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _next() {
    if (_step == 0 && _name.text.trim().isEmpty) {
      showSnack(context, 'Нэрээ оруулна уу', error: true);
      return;
    }
    if (_step < _steps - 1) {
      setState(() => _step++);
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final last = _step == _steps - 1;
    return Scaffold(
      appBar: AppBar(
        leading: _step > 0 ? BackButton(onPressed: () => setState(() => _step--)) : const SizedBox(),
        title: Row(children: List.generate(_steps, (i) => Expanded(
          child: Container(
            height: 3,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(color: i <= _step ? AppColors.orange : c.border, borderRadius: BorderRadius.circular(2)),
          ),
        ))),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(children: [
            Expanded(child: SingleChildScrollView(child: [_basic(c), _skillsStep(c), _interests(c)][_step])),
            GradientButton(label: last ? 'Дуусгах' : 'Үргэлжлүүлэх', loading: _saving, onPressed: _next),
            if (!_isRecruiter)
              TextButton(
                onPressed: last ? _finish : () => setState(() => _step++),
                child: Text('Түр алгасах', style: TextStyle(color: c.textSecondary, fontSize: 12)),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _basic(AppPalette c) => Column(children: [
        const SizedBox(height: 8),
        const Text('Профайл тохируулах', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(_isRecruiter ? 'Ажил горилогчдод таныг танилцуулна уу' : 'Илүү тохирох ажил олохын тулд мэдээллээ оруулна уу!', textAlign: TextAlign.center, style: TextStyle(color: c.textSecondary, fontSize: 12)),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: _pickAvatar,
          child: CircleAvatar(
            radius: 42,
            backgroundColor: c.surfaceAlt,
            backgroundImage: _avatarUrl != null ? NetworkImage(_avatarUrl!) : null,
            child: _avatarUrl == null ? const Icon(Icons.camera_alt_outlined, color: AppColors.orange) : null,
          ),
        ),
        const SizedBox(height: 20),
        AppTextField(controller: _name, hint: _isRecruiter ? 'Нэр эсвэл байгууллагын нэр' : 'Бүтэн нэр', icon: Icons.person_outline),
        const SizedBox(height: 12),
        AppTextField(controller: _phone, hint: 'Утасны дугаар', icon: Icons.phone_outlined, keyboard: TextInputType.phone),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _gender,
          hint: const Text('Хүйс'),
          items: L.items(L.genders),
          onChanged: (v) => setState(() => _gender = v),
        ),
        if (!_isRecruiter) ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _role,
            items: L.items(L.roles),
            onChanged: (v) => setState(() => _role = v!),
          ),
          if (_role == 'Student') ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _university,
              isExpanded: true,
              hint: const Text('Их, дээд сургуулиа сонгоно уу'),
              items: kUniversities.map((e) => DropdownMenuItem(value: e, child: Text(e, overflow: TextOverflow.ellipsis))).toList(),
              onChanged: (v) => setState(() => _university = v),
            ),
          ],
        ],
      ]);

  Widget _skillsStep(AppPalette c) {
    final q = _skillSearch.text.toLowerCase();
    final list = kSkills.where((s) => s.toLowerCase().contains(q)).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 8),
      const Center(child: Text('Ур чадвар, туршлага', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
      Center(child: Text('Танд юу сайн вэ гэдгээ хэлээрэй!', style: TextStyle(color: c.textSecondary, fontSize: 12))),
      const SizedBox(height: 18),
      AppTextField(controller: _skillSearch, hint: 'Ур чадвараар хайх', icon: Icons.search, onChanged: (_) => setState(() {})),
      const SizedBox(height: 16),
      Wrap(
        spacing: 8, runSpacing: 8,
        children: list.map((s) => SelectChip(label: s, selected: _skills.contains(s), onTap: () => setState(() => _skills.contains(s) ? _skills.remove(s) : _skills.add(s)))).toList(),
      ),
    ]);
  }

  Widget _interests(AppPalette c) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 8),
        const Center(child: Text('Таны ажлын сонирхол', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.orange))),
        Center(child: Text('Хаана ажиллахыг хүсэж байгаагаа хэлээрэй!', style: TextStyle(color: c.textSecondary, fontSize: 12))),
        const SizedBox(height: 18),
        AppTextField(controller: _location, hint: 'Байршил оруулах (жишээ: Улаанбаатар)', icon: Icons.location_on_outlined),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: kWorkPrefs.map((s) => SelectChip(label: s, selected: _prefs.contains(s), onTap: () => setState(() => _prefs.contains(s) ? _prefs.remove(s) : _prefs.add(s)))).toList(),
        ),
      ]);
}
