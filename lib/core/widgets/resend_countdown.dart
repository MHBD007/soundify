import 'dart:async';

import 'package:flutter/material.dart';

/// "ارسال مجدد کد" button with a countdown (required by the OTP and reset flows).
///
/// Starts counting from [seconds] as soon as it is built. When the countdown
/// reaches 0 the button is enabled; pressing it calls [onResend], which must
/// return the new waiting time (the server's `resend_after`).
class ResendCountdown extends StatefulWidget {
  const ResendCountdown({super.key, required this.seconds, required this.onResend});

  final int seconds;
  final Future<int> Function() onResend;

  @override
  State<ResendCountdown> createState() => _ResendCountdownState();
}

class _ResendCountdownState extends State<ResendCountdown> {
  Timer? _timer;
  late int _left = widget.seconds;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _left = _left > 0 ? _left - 1 : 0);
      if (_left == 0) t.cancel();
    });
  }

  Future<void> _resend() async {
    setState(() => _busy = true);
    try {
      final next = await widget.onResend();
      if (!mounted) return;
      setState(() => _left = next);
      _start();
    } catch (_) {
      // the caller shows the error; keep the button enabled for another try
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final waiting = _left > 0;
    return TextButton(
      onPressed: (waiting || _busy) ? null : _resend,
      child: Text(waiting ? 'ارسال مجدد کد تا $_left ثانیه دیگر' : 'ارسال مجدد کد'),
    );
  }
}
