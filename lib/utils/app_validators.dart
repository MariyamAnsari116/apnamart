// Checks for the text boxes of the forms.
// Each function returns null when the text is OK, or an error message.
class AppValidators {
  static String? fullName(String? value) {
    if (value == null || value.trim().length < 2) {
      return 'Enter your full name';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter your email address';
    }
    if (!value.contains('@') || !value.contains('.')) {
      return 'Enter a valid email address';
    }
    return null;
  }

  // mobile number without +92. Example: 3001234567
  static String? mobile(String? value) {
    String number = (value ?? '').replaceAll(' ', '');
    if (number.length != 10 || !number.startsWith('3')) {
      return 'Enter a valid mobile number, e.g. 300 1234567';
    }
    return null;
  }

  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter your password';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    return null;
  }

  static String? newPassword(String? value) {
    if (value == null || value.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    return null;
  }

  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }
}
