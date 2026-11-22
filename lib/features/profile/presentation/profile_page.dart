import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/biometric_service.dart';
import '../../../core/security/device_security_service.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/loading_button.dart';
import '../../../shared/models/app_user.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../player/data/player_controller.dart';

/// Profile + security settings: account info, biometric switch,
/// root/emulator warning and logout.
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  bool _bioEnabled = false;

  @override
  void initState() {
    super.initState();
    ref.read(biometricServiceProvider).isEnabled().then((v) {
      if (mounted) setState(() => _bioEnabled = v);
    });
  }

  Future<void> _toggleBiometric(bool on) async {
    final bio = ref.read(biometricServiceProvider);
    if (on) {
      final ok = await bio.enable();
      if (!mounted) return;
      if (!ok) {
        showSnack(context, 'بیومتریک در این دستگاه فعال نیست یا تأیید نشد.');
        return;
      }
    } else {
      await bio.disable();
    }
    if (mounted) setState(() => _bioEnabled = on);
  }

  Future<void> _logout() async {
    await ref.read(audioPlayerProvider).stop();
    await ref.read(authControllerProvider.notifier).logout(); // router -> /login
  }

  @override
  Widget build(BuildContext context) {
    final security = ref.watch(deviceSecurityProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('پروفایل')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 130,
            child: AsyncValueView<AppUser>(
              value: ref.watch(meProvider),
              onRetry: () => ref.invalidate(meProvider),
              data: (u) => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircleAvatar(radius: 32, child: Icon(Icons.person, size: 36)),
                  const SizedBox(height: 8),
                  Text(u.shownName, style: Theme.of(context).textTheme.titleMedium),
                  Text(u.email, textDirection: TextDirection.ltr),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('امنیت', style: Theme.of(context).textTheme.titleMedium),
          SwitchListTile(
            secondary: const Icon(Icons.fingerprint),
            title: const Text('ورود با اثر انگشت / چهره'),
            subtitle: const Text('هنگام باز کردن برنامه هویت شما تأیید می‌شود'),
            value: _bioEnabled,
            onChanged: _toggleBiometric,
          ),
          security.when(
            loading: () => const ListTile(
              leading: SizedBox(
                  height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              title: Text('در حال بررسی امنیت دستگاه...'),
            ),
            error: (_, _) => const SizedBox.shrink(),
            data: (st) => Card(
              color: st.isSafe ? null : Theme.of(context).colorScheme.errorContainer,
              child: ListTile(
                leading: Icon(
                  st.isSafe ? Icons.verified_user_outlined : Icons.warning_amber_rounded,
                  color: st.isSafe ? Colors.green : null,
                ),
                title: Text(st.isSafe ? 'وضعیت امنیت دستگاه' : 'هشدار امنیتی'),
                subtitle: Text(st.warning ?? 'دستگاه روت نشده و شبیه‌ساز نیست.'),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.tonalIcon(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text('خروج از حساب'),
          ),
        ],
      ),
    );
  }
}
