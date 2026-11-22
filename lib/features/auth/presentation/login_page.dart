import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/loading_button.dart';
import '../data/auth_repository.dart';
import 'auth_controller.dart';
import 'otp_page.dart';

/// REFERENCE PAGE: Register / OTP / Reset pages follow this same pattern
/// (Form + validators + loading flag + ApiException -> SnackBar).
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key, this.prefilledEmail});

  final String? prefilledEmail;

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.prefilledEmail);
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).login(
            email: _email.text.trim(),
            password: _password.text,
          );
      ref.read(authControllerProvider.notifier).markAuthenticated(); // router -> /home
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isNotVerified) {
        // Registered but never confirmed the e-mail: send them to the code page.
        showSnack(context, 'حساب شما هنوز تأیید نشده است. کد تأیید را وارد کنید.');
        context.push('/otp', extra: OtpArgs(email: _email.text.trim()));
      } else {
        showSnack(context, e.message);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.graphic_eq_rounded,
                      size: 64, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 8),
                  Text('ورود به Soundify',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(labelText: 'ایمیل'),
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    obscureText: _obscure,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                      labelText: 'رمز عبور',
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: Validators.password,
                  ),
                  const SizedBox(height: 20),
                  LoadingButton(label: 'ورود', loading: _loading, onPressed: _submit),
                  TextButton(
                    onPressed: () => context.push('/otp'),
                    child: const Text('تأیید حساب با کد یکبار مصرف'),
                  ),
                  TextButton(
                    onPressed: () => context.push('/reset'),
                    child: const Text('فراموشی رمز عبور'),
                  ),
                  TextButton(
                    onPressed: () => context.push('/register'),
                    child: const Text('حساب ندارید؟ ثبت‌نام'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
