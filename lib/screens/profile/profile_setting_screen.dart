import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants.dart';
import '../../core/labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/inputs.dart';
import '../../repositories/auth_repository.dart';

class ProfileSettingScreen extends ConsumerStatefulWidget {
  const ProfileSettingScreen({super.key});
  @override
  ConsumerState<ProfileSettingScreen> createState() => _ProfileSettingScreenState();
}

class _ProfileSettingScreenState extends ConsumerState<ProfileSettingScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String? _gender;
  String? _role;
  String? _avatar;
  String? _university;
  bool _loaded = false;
  bool _saving = false;

  Future<void> _pick() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
    if (img == null) return;
    try {
      final url = await ref.read(authRepoProvider).uploadAvatar(await img.readAsBytes(), img.name.split('.').last);
      setState(() => _avatar = url);
    } catch (e) {
      if (mounted) showSnack(context, 'Зураг оруулж чадсангүй: $e', error: true);
    }
  }

  Future<void> _save(bool isRecruiter) async {
    setState(() => _saving = true);
    try {
      await ref.read(authRepoProvider).updateProfile({
        'full_name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'gender': _gender,
        if (!isRecruiter) 'role': _role,
        'avatar_url': _avatar,
        'university': (!isRecruiter && _role == 'Student') ? _university : null,
      });
      ref.invalidate(profileProvider);
      if (mounted) {
        showSnack(context, 'Профайл шинэчлэгдлээ');
        context.pop();
      }
    } catch (e) {
      if (mounted) showSnack(context, '$e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(profileProvider).valueOrNull;
    if (p != null && !_loaded) {
      _name.text = p.fullName ?? '';
      _phone.text = p.phone ?? '';
      _gender = p.gender;
      _role = p.role ?? 'Student';
      _avatar = p.avatarUrl;
      _university = p.university;
      _loaded = true;
    }
    final isRecruiter = p?.isRecruiter ?? false;
    final c = context.c;
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop()), title: const Text('Профайл тохиргоо')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Center(
          child: GestureDetector(
            onTap: _pick,
            child: Stack(children: [
              CircleAvatar(radius: 44, backgroundColor: c.surfaceAlt, backgroundImage: _avatar != null ? NetworkImage(_avatar!) : null, child: _avatar == null ? const Icon(Icons.person, size: 36) : null),
              Positioned(right: 0, bottom: 0, child: Container(padding: const EdgeInsets.all(5), decoration: const BoxDecoration(color: AppColors.orange, shape: BoxShape.circle), child: const Icon(Icons.edit, size: 12, color: Colors.white))),
            ]),
          ),
        ),
        const SizedBox(height: 20),
        _label(c, 'Нэр'), AppTextField(controller: _name, hint: 'Бүтэн нэр', icon: Icons.person_outline),
        _label(c, 'И-мэйл'),
        TextFormField(initialValue: p?.email ?? '', enabled: false, decoration: const InputDecoration(prefixIcon: Icon(Icons.email_outlined, size: 18))),
        _label(c, 'Утас'), AppTextField(controller: _phone, hint: 'Утасны дугаар', icon: Icons.phone_outlined, keyboard: TextInputType.phone),
        _label(c, 'Хүйс'),
        DropdownButtonFormField<String>(value: _gender, items: L.items(L.genders), onChanged: (v) => setState(() => _gender = v)),
        if (!isRecruiter) ...[
          _label(c, 'Төрөл'),
          DropdownButtonFormField<String>(value: _role, items: L.items(L.roles), onChanged: (v) => setState(() => _role = v)),
          if (_role == 'Student') ...[
            _label(c, 'Сургууль'),
            DropdownButtonFormField<String>(
              value: kUniversities.contains(_university) ? _university : null,
              isExpanded: true,
              hint: const Text('Их, дээд сургуулиа сонгоно уу'),
              items: kUniversities.map((e) => DropdownMenuItem(value: e, child: Text(e, overflow: TextOverflow.ellipsis))).toList(),
              onChanged: (v) => setState(() => _university = v),
            ),
          ],
        ],
        const SizedBox(height: 24),
        GradientButton(label: 'Өөрчлөлтийг хадгалах', loading: _saving, onPressed: () => _save(isRecruiter)),
      ]),
    );
  }

  Widget _label(AppPalette c, String t) => Padding(padding: const EdgeInsets.only(top: 14, bottom: 6), child: Text(t, style: TextStyle(color: c.textSecondary, fontSize: 11)));
}
