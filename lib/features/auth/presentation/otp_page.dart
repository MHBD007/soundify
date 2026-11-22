import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/loading_button.dart';
import '../../../core/widgets/resend_countdown.dart';
import '../data/auth_repository.dart';

/// Arguments passed through `context.push('/otp', extra: OtpArgs(...))`.
class OtpArgs {
  const OtpArgs({this.email, this.codeSent = false});

  final String? email;

  /// true when the server already e-mailed a code (right after register).
  final bool codeSent;
}

/// E-mail code (OTP) page, two steps in one screen:
///   1) enter e-mail -> POST /auth/otp/request
///   2) enter the 6-digit code -> POST /auth/otp/verify, with a resend countdown
///
/// On this server verifying the code VERIFIES THE ACCOUNT (no tokens come back),
/// so on success we send the user to the login page.
class OtpPage extends ConsumerStatefulWidget {
  const OtpPage({super.key, this.args});

  final OtpArgs? args;

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends ConsumerState<OtpPage> {
  final _emailForm = GlobalKey<FormState>();
  final _codeForm = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.args?.email);
  final _code = TextEditingController();

  late bool _codeSent = widget.args?.codeSent ?? false;
  int _resendAfter = 60;
  int _sendCount = 0; // changes the countdown key so it restarts
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  /// Asks the server for a code; returns the countdown length in seconds.
  Future<int> _sendCode() async {
    try {
      final info = await ref.read(authRepositoryProvider).requestOtp(_email.text.trim());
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

  Future<void> _verify() async {
    if (!_codeForm.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final email = _email.text.trim();
      await ref.read(authRepositoryProvider).verifyOtp(email: email, code: _code.text.trim());
      if (!mounted) return;
      showSnack(context, 'حساب شما تأیید شد. اکنون وارد شوید.');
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
      appBar: AppBar(title: const Text('تأیید با کد یکبار مصرف')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: _codeSent ? _stepCode() : _stepEmail(),
        ),
      ),
    );
  }

  Widget _stepEmail() => Form(
        key: _emailForm,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('ایمیل خود را وارد کنید تا کد تأیید برایتان ارسال شود.'),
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

  Widget _stepCode() => Form(
        key: _codeForm,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('کد ${Validators.otpLength} رقمی به ${_email.text.trim()} ارسال شد.'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _code,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              maxLength: Validators.otpLength,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(fontSize: 24, letterSpacing: 8),
              decoration: const InputDecoration(labelText: 'کد تأیید', counterText: ''),
              validator: Validators.otp,
            ),
            const SizedBox(height: 12),
            LoadingButton(label: 'تأیید', loading: _loading, onPressed: _verify),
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
