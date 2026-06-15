// lib/validators/app_validator.dart

/// Reusable validator class — separates validation logic from UI components.
/// All methods return null if valid, or an error message string if invalid.
class AppValidator {
  AppValidator._(); // Private constructor — static utility class

  // ─── Email Validation ───────────────────────────────────────────────────────

  /// Validates proper email format using regex.
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  // ─── Password Validation ────────────────────────────────────────────────────

  /// Validates password against security rules:
  /// - Minimum 6 characters
  /// - At least 1 uppercase letter
  /// - At least 1 special character
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least 1 uppercase letter';
    }

    if (!RegExp(r'''[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\;'`~/]''').hasMatch(value)) {
      return 'Password must contain at least 1 special character';
    }

    return null;
  }

  /// Validates that confirm password matches the original password.
  static String? validateConfirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != original) {
      return 'Passwords do not match';
    }

    return null;
  }

  // ─── Empty Field Validation ─────────────────────────────────────────────────

  /// Validates that a field is not empty.
  static String? validateNotEmpty(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }

    return null;
  }

  /// Validates first name — letters only, no numbers or special chars.
  static String? validateFirstName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'First name is required';
    }

    if (value.trim().length < 2) {
      return 'First name must be at least 2 characters';
    }

    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
      return 'First name can only contain letters';
    }

    return null;
  }

  /// Validates last name — letters only, no numbers or special chars.
  static String? validateLastName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Last name is required';
    }

    if (value.trim().length < 2) {
      return 'Last name must be at least 2 characters';
    }

    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
      return 'Last name can only contain letters';
    }

    return null;
  }

  /// Validates gender selection.
  static String? validateGender(dynamic value) {
    if (value == null) {
      return 'Please select your gender';
    }

    return null;
  }

  // ─── Password Strength Helpers ──────────────────────────────────────────────

  /// Returns a strength score from 0–4 for UI feedback.
  static int passwordStrength(String password) {
    int score = 0;

    if (password.length >= 6) score++;
    if (password.length >= 10) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'''[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\;'`~/]''').hasMatch(password)) {
      score++;
    }

    return score;
  }

  /// Returns a label for the password strength score.
  static String passwordStrengthLabel(int score) {
    switch (score) {
      case 0:
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Strong';
      default:
        return '';
    }
  }
}