/// Shared client-side form validators.
abstract final class AppValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static final RegExp _indianPhoneRegex = RegExp(r'^[6-9]\d{9}$');

  static bool isValidEmail(String value) => _emailRegex.hasMatch(value.trim());

  static bool isValidIndianPhone(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 12 && digits.startsWith('91')) {
      return _indianPhoneRegex.hasMatch(digits.substring(2));
    }
    return _indianPhoneRegex.hasMatch(digits);
  }

  static bool isValidOtp(String value) =>
      RegExp(r'^\d{6}$').hasMatch(value.trim());

  static bool isStrongPassword(String value) => value.trim().length >= 8;

  static bool hasPasswordComplexity(String value) =>
      RegExp(r'[A-Z]').hasMatch(value) &&
      RegExp(r'[a-z]').hasMatch(value) &&
      RegExp(r'\d').hasMatch(value);
}
