import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/security/biometric_service.dart';
import '../../../core/storage/app_prefs.dart';
import '../../auth/presentation/auth_controller.dart';

/// Logo screen. While it is shown we (1) look for a saved session in secure
/// storage and (2) ask for the fingerprint if the user turned biometric on.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    await ref.read(authControllerProvider.notifier).bootstrap();
    if (!mounted) return;
    if (ref.read(authControllerProvider) == AuthStatus.authenticated) {
      await _unlock();
    } else {
      final seen = await ref.read(appPrefsProvider).isOnboardingSeen();
      if (!mounted) return;
      context.go(seen ? '/login' : '/onboarding');
    }
  }

  Future<void> _unlock() async {
    final bio = ref.read(biometricServiceProvider);
    if (await bio.isEnabled() && await bio.isAvailable()) {
      if (mounted) setState(() => _locked = false);
      final ok = await bio.authenticate();
      if (!mounted) return;
      if (!ok) {
        setState(() => _locked = true);
        return;
      }
    }
    if (mounted) context.go('/home');
  }

  Future<void> _usePassword() async {
    await ref.read(authControllerProvider.notifier).logout();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.graphic_eq_rounded, size: 96, color: scheme.primary),
            const SizedBox(height: 12),
            Text('Soundify', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 32),
            if (_locked) ...[
              const Icon(Icons.fingerprint, size: 48),
              const SizedBox(height: 8),
              const Text('برای ادامه هویت خود را تأیید کنید'),
              const SizedBox(height: 12),
              FilledButton(onPressed: _unlock, child: const Text('تلاش مجدد')),
              TextButton(onPressed: _usePassword, child: const Text('ورود با رمز عبور')),
            ] else
              const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
        ),
      ),
    );
  }
}
