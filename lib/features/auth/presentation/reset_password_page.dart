import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/loading_button.dart';
import '../../../core/widgets/resend_countdown.dart';
import '../data/auth_repository.dart';

/// Forgot password, two steps in one screen:
///   1) e-mail  -> POST /auth/password/reset/request
///   2) code + new password -> POST /auth/password/reset/confirm
class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final _emailForm = GlobalKey<FormState>();
  final _confirmForm = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _codeSent = false;
  int _resendAfter = 60;
  int _sendCount = 0;
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    for (final c in [_email, _code, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<int> _sendCode() async {
    try {
      final info = await ref.read(authRepositoryProvider).requestReset(_email.text.trim());
      return info.resendAfter;
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
      rethrow;
    }
  }

  Future<void> _onSendPressed() async {
    if (!_emailForm.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final secs = await _sendCode();
      if (!mounted) return;
      setState(() {
        _resendAfter = secs;
        _sendCount++;
        _codeSent = true;
      });
    } on ApiException {
      // message already shown by _sendCode
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _confirmReset() async {
    if (!_confirmForm.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final email = _email.text.trim();
      await ref.read(authRepositoryProvider).confirmReset(
            email: email,
            code: _code.text.trim(),
            newPassword: _password.text,
          );
      if (!mounted) return;
      showSnack(context, 'رمز عبور تغییر کرد. با رمز جدید وارد شوید.');
      context.go('/login', extra: email);
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فراموشی رمز عبور')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: _codeSent ? _stepConfirm() : _stepEmail(),
        ),
      ),
    );
  }

  Widget _stepEmail() => Form(
        key: _emailForm,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('ایمیل حساب خود را وارد کنید تا کد بازیابی برایتان ارسال شود.'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(labelText: 'ایمیل'),
              validator: Validators.email,
            ),
            const SizedBox(height: 20),
            LoadingButton(label: 'ارسال کد', loading: _loading, onPressed: _onSendPressed),
          ],
        ),
      );

  Widget _stepConfirm() => Form(
        key: _confirmForm,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('کد بازیابی به ${_email.text.trim()} ارسال شد.'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _code,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              maxLength: Validators.otpLength,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(fontSize: 24, letterSpacing: 8),
              decoration: const InputDecoration(labelText: 'کد بازیابی', counterText: ''),
              validator: Validators.otp,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              obscureText: _obscure,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: 'رمز عبور جدید',
                helperText: 'حداقل ${Validators.minPasswordLength} کاراکتر',
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: Validators.password,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirm,
              obscureText: _obscure,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(labelText: 'تکرار رمز عبور جدید'),
              validator: Validators.confirmPassword(() => _password.text),
            ),
            const SizedBox(height: 20),
            LoadingButton(label: 'ثبت رمز جدید', loading: _loading, onPressed: _confirmReset),
            ResendCountdown(
              key: ValueKey(_sendCount),
              seconds: _resendAfter,
              onResend: _sendCode,
            ),
            TextButton(
              onPressed: () => setState(() => _codeSent = false),
              child: const Text('تغییر ایمیل'),
            ),
          ],
        ),
      );
}
