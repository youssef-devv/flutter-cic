class Validators {
  static String? requiredText(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? positiveInt(String? value, String fieldName) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$fieldName is required.';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed <= 0) {
      return '$fieldName must be a whole number greater than 0.';
    }
    return null;
  }

  static String? nonNegativeDouble(String? value, String fieldName) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$fieldName is required.';
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed < 0) {
      return '$fieldName must be 0 or greater.';
    }
    return null;
  }

  static String? validEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email is required.';
    }
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? validDate(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Date is required.';
    }
    final datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (!datePattern.hasMatch(trimmed) || DateTime.tryParse(trimmed) == null) {
      return 'Use YYYY-MM-DD format.';
    }
    return null;
  }
}