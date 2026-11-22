import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safe_device/safe_device.dart';

/// Result of the device integrity check (Part 1, item 6 of the doc).
class DeviceSecurityStatus {
  const DeviceSecurityStatus({required this.isRooted, required this.isEmulator});

  final bool isRooted;
  final bool isEmulator;

  bool get isSafe => !isRooted && !isEmulator;

  /// Persian text for the warning card, null when the device looks safe.
  String? get warning {
    if (isRooted && isEmulator) return 'این دستگاه روت‌شده و شبیه‌ساز است؛ امنیت اطلاعات شما تضمین نمی‌شود.';
    if (isRooted) return 'این دستگاه روت شده است؛ امنیت اطلاعات شما تضمین نمی‌شود.';
    if (isEmulator) return 'برنامه روی شبیه‌ساز (Emulator) اجرا شده است.';
    return null;
  }

  static const unknown = DeviceSecurityStatus(isRooted: false, isEmulator: false);
}

/// Wraps `safe_device`. A failing check never blocks the app: it only warns.
class DeviceSecurityService {
  Future<DeviceSecurityStatus> check() async {
    try {
      final rooted = await SafeDevice.isJailBroken;
      final real = await SafeDevice.isRealDevice;
      return DeviceSecurityStatus(isRooted: rooted, isEmulator: !real);
    } catch (_) {
      return DeviceSecurityStatus.unknown;
    }
  }
}

final deviceSecurityProvider = FutureProvider<DeviceSecurityStatus>(
  (ref) => DeviceSecurityService().check(),
);
