/// Pure Dart validation and normalization helpers for authentication inputs.
abstract final class AuthValidators {
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  /// Trims whitespace and lowercases an email address.
  static String normalizeEmail(String email) => email.trim().toLowerCase();

  /// Validates a display name (2–40 characters after trimming).
  static String? validateDisplayName(String value) {
    final trimmed = value.trim();
    if (trimmed.length < 2 || trimmed.length > 40) {
      return 'Name must be 2–40 characters';
    }
    return null;
  }

  /// Validates an email address.
  static String? validateEmail(String value) {
    final normalized = normalizeEmail(value);
    if (normalized.isEmpty || !_emailPattern.hasMatch(normalized)) {
      return 'Enter a valid email';
    }
    return null;
  }

  /// Validates a password for registration (minimum 8 characters).
  static String? validatePassword(String value) {
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  /// Validates that a login password is not empty.
  static String? validateLoginPassword(String value) {
    if (value.isEmpty) {
      return 'Password is required';
    }
    return null;
  }

  /// Validates that [confirmPassword] matches [password].
  static String? validateConfirmPassword(
    String password,
    String confirmPassword,
  ) {
    if (confirmPassword != password) {
      return 'Passwords do not match';
    }
    return null;
  }
}
