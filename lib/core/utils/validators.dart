/// Form validators. Return null when valid, otherwise a Persian error message.
class Validators {
  Validators._();

  static final _email = RegExp(r'^[\w.+-]+@([\w-]+\.)+[\w-]{2,}$');
  static final _username = RegExp(r'^[A-Za-z0-9_.]{3,}$');

  /// Server rule (OpenAPI): `minLength: 8` for password and new_password.
  static const minPasswordLength = 8;

  /// Verification codes are 6 digits (register doc: "6-digit OTP").
  static const otpLength = 6;

  static String? email(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'ایمیل را وارد کنید';
    if (!_email.hasMatch(s)) return 'ایمیل معتبر نیست';
    return null;
  }

  static String? password(String? v) {
    final s = v ?? '';
    if (s.isEmpty) return 'رمز عبور را وارد کنید';
    if (s.length < minPasswordLength) {
      return 'رمز عبور باید حداقل $minPasswordLength کاراکتر باشد';
    }
    return null;
  }

  static String? Function(String?) confirmPassword(String Function() original) =>
      (v) => v == original() ? null : 'رمز عبور و تکرار آن یکسان نیست';

  /// Required by the register endpoint. Letters/digits/`_`/`.`, at least 3 chars.
  static String? username(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'نام کاربری را وارد کنید';
    if (!_username.hasMatch(s)) {
      return 'نام کاربری: حداقل ۳ حرف انگلیسی، عدد، _ یا .';
    }
    return null;
  }

  static String? otp(String? v) {
    final s = v?.trim() ?? '';
    if (s.length != otpLength || int.tryParse(s) == null) {
      return 'کد $otpLength رقمی را وارد کنید';
    }
    return null;
  }

  static String? required(String? v, [String label = 'این فیلد']) =>
      (v == null || v.trim().isEmpty) ? '$label الزامی است' : null;
}
