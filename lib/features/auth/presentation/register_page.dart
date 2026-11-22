import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/loading_button.dart';
import '../data/auth_repository.dart';
import 'otp_page.dart';

/// Register: email + username + password (+ optional display name).
/// The server creates an UNVERIFIED account and e-mails a 6-digit code, so on
/// success we jump straight to the code page (step 2, countdown running).
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _username = TextEditingController();
  final _displayName = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    for (final c in [_email, _username, _displayName, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final email = _email.text.trim();
      await ref.read(authRepositoryProvider).register(
            email: email,
            username: _username.text.trim(),
            password: _password.text,
            displayName: _displayName.text.trim(),
          );
      if (!mounted) return;
      showSnack(context, 'ثبت‌نام انجام شد. کد تأیید به ایمیل شما ارسال شد.');
      context.pushReplacement('/otp', extra: OtpArgs(email: email, codeSent: true));
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ثبت‌نام')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'ایمیل'),
                  validator: Validators.email,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _username,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'نام کاربری (انگلیسی)'),
                  validator: Validators.username,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _displayName,
                  decoration: const InputDecoration(labelText: 'نام نمایشی (اختیاری)'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: 'رمز عبور',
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
                  decoration: const InputDecoration(labelText: 'تکرار رمز عبور'),
                  validator: Validators.confirmPassword(() => _password.text),
                ),
                const SizedBox(height: 20),
                LoadingButton(label: 'ثبت‌نام', loading: _loading, onPressed: _submit),
                TextButton(
                  onPressed: () => context.pop(),
                  child: const Text('حساب دارید؟ ورود'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
