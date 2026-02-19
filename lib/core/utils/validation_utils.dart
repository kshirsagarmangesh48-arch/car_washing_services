class ValidationUtils {
  static final RegExp _emailRegExp = RegExp(
    r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
  );

  static bool isValidEmail(String email) {
    if (email.isEmpty) return false;
    return _emailRegExp.hasMatch(email);
  }

  static bool isValidPassword(String password) {
    return password.length >= 6;
  }

  static bool isValidPhoneNumber(String phone) {
    // Basic validation for 10 digits
    return RegExp(r'^[0-9]{10}$').hasMatch(phone);
  }

  static bool isValidPincode(String pincode) {
    // Basic validation for 6 digits
    return RegExp(r'^[0-9]{6}$').hasMatch(pincode);
  }

  static bool isNotEmpty(String? value) {
    return value != null && value.trim().isNotEmpty;
  }
}
