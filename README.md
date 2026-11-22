# Soundify

اپلیکیشن استریم موسیقی با Flutter (فقط Android) برای پروژه میان‌ترم. به API سرور درس وصل می‌شود:
`https://soundify.easyfound.ir/api/v1` (مستندات: `/docs`، اسکیما: `/schema`، کپی اسکیما در `docs/openapi.json`).

## قابلیت‌ها

- **احراز هویت:** ثبت‌نام، ورود، تأیید حساب با کد یکبار مصرف (با شمارش معکوس ارسال مجدد)، فراموشی رمز دو مرحله‌ای.
- **نشست امن:** توکن‌ها فقط در `flutter_secure_storage`؛ تمدید خودکار access token با Interceptor.
- **امنیت:** قفل بیومتریک (اثر انگشت/چهره) و هشدار روت/شبیه‌ساز در صفحه پروفایل.
- **شبکه:** کلاینت Dio با Base URL، timeout و مدیریت خطا؛ حالت‌های Loading / Empty / Error با دکمه تلاش مجدد.
- **کاتالوگ:** آهنگ‌های منتخب، همه آهنگ‌ها، جستجوی زنده با Debounce.
- **پلی‌لیست و علاقه‌مندی:** ساخت/ویرایش/حذف پلی‌لیست، افزودن و حذف آهنگ، لایک و آن‌لایک آنی.
- **پخش:** استریم از سرور، پلیر تمام‌صفحه با seek، مینی‌پلیر، پخش در پس‌زمینه و کنترل از نوتیفیکیشن.
- **UI:** onboarding فقط بار اول، splash، RTL فارسی و حالت تاریک.

## پیش‌نیازها

- Flutter SDK (Dart ^3.13.5) و Android SDK
- دستگاه یا شبیه‌ساز اندروید (برای تست بیومتریک و روت‌چک، دستگاه واقعی بهتر است)

## اجرا

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

اگر دسترسی به pub.dev محدود است، قبل از `pub get` این متغیرها را تنظیم کنید:

```powershell
$env:PUB_HOSTED_URL="https://pub.flutter-io.cn"
$env:FLUTTER_STORAGE_BASE_URL="https://storage.flutter-io.cn"
```

## ساخت APK ریلیز (arm64-v8a)

```bash
flutter build apk --release --target-platform android-arm64
```

خروجی: `build/app/outputs/flutter-apk/app-release.apk`

## ساختار پروژه

```
lib/
  main.dart, app.dart          نقطه شروع، تم، زبان فارسی
  core/
    constants/                 آدرس‌های API
    network/                   Dio، Interceptor، ApiException
    router/                    go_router و گارد ورود
    security/                  بیومتریک، چک root/emulator
    storage/                   توکن امن و فلگ‌ها
    theme, utils, widgets/
  features/
    auth, splash, onboarding, home, search, library, player, profile, shell
  shared/                      مدل‌ها و ویجت‌های مشترک (TrackTile، MiniPlayer ...)
```

مدیریت وضعیت: Riverpod. ناوبری: go_router.

## کتابخانه‌های استفاده‌شده

| کتابخانه | کاربرد |
|---|---|
| flutter_riverpod | مدیریت وضعیت |
| go_router | ناوبری و گارد ورود |
| dio | ارتباط با API |
| flutter_secure_storage | ذخیره امن توکن‌ها |
| shared_preferences | فلگ‌های غیرحساس (onboarding، بیومتریک) |
| local_auth | بیومتریک |
| safe_device | تشخیص root و emulator |
| just_audio | پخش و استریم |
| just_audio_background | سرویس پس‌زمینه و نوتیفیکیشن مدیا |
| cached_network_image | کاور آهنگ‌ها |
| intl, flutter_localizations | محلی‌سازی فارسی |

## نکات API

- OTP توکن نمی‌دهد؛ فقط حساب را تأیید می‌کند و بعد باید با رمز وارد شد.
- لیست‌ها صفحه‌بندی‌شده‌اند (`count`, `next`, `results`)؛ مدت آهنگ بر حسب ثانیه است.
- شناسه پلی‌لیست عددی و شناسه آهنگ رشته‌ای است.
