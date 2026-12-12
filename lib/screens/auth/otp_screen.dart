import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/inputs.dart';
import '../../repositories/auth_repository.dart';

/// Used by both sign-up verification and forgot-password.
class OtpScreen extends ConsumerStatefulWidget {
  final String email;
  final bool recovery;
  const OtpScreen({super.key, required this.email, required this.recovery});
  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _code = TextEditingController();
  Timer? _timer;
  int _left = 60;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _left = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_left == 0) {
        t.cancel();
      } else {
        setState(() => _left--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_code.text.length < 6) {
      showSnack(context, '6 оронтой кодоо оруулна уу', error: true);
      return;
    }
    setState(() => _loading = true);
    try {
      final repo = ref.read(authRepoProvider);
      if (widget.recovery) {
        await repo.verifyRecoveryOtp(widget.email, _code.text);
        if (mounted) context.go('/set-password');
      } else {
        await repo.verifySignupOtp(widget.email, _code.text);
        if (mounted) context.go('/profile-setup');
      }
    } on AuthException catch (e) {
      if (mounted) showSnack(context, authMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    try {
      final repo = ref.read(authRepoProvider);
      widget.recovery ? await repo.sendRecoveryOtp(widget.email) : await repo.resendSignupOtp(widget.email);
      _startTimer();
      if (mounted) showSnack(context, 'Код дахин илгээгдлээ');
    } on AuthException catch (e) {
      if (mounted) showSnack(context, authMessage(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final theme = PinTheme(
      width: 46,
      height: 54,
      textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: c.border)),
    );
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop())),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            Text('И-мэйл баталгаажуулалт', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Баталгаажуулах код ${widget.email} хаяг руу илгээгдлээ', textAlign: TextAlign.center, style: TextStyle(color: c.textSecondary, fontSize: 12)),
            const SizedBox(height: 28),
            Pinput(
              length: 6,
              controller: _code,
              defaultPinTheme: theme,
              focusedPinTheme: theme.copyWith(decoration: theme.decoration!.copyWith(border: Border.all(color: AppColors.orange))),
              onCompleted: (_) => _verify(),
            ),
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (_left > 0) Text('00:${_left.toString().padLeft(2, '0')}  ', style: const TextStyle(color: AppColors.red, fontSize: 12)),
              GestureDetector(
                onTap: _left == 0 ? _resend : null,
                child: Text('Дахин илгээх', style: TextStyle(fontSize: 12, color: _left == 0 ? AppColors.orange : c.textSecondary)),
              ),
            ]),
            const SizedBox(height: 20),
            GradientButton(label: 'Үргэлжлүүлэх', loading: _loading, onPressed: _verify),
          ]),
        ),
      ),
    );
  }
}
