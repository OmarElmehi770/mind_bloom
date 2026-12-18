/// Form validators returning a user-friendly message or `null` when valid.
///
/// Messages explain how to fix the problem (NFR-20).
abstract final class Validators {
  static final _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  static String? required(String? value, {String field = 'This field'}) =>
      (value == null || value.trim().isEmpty) ? '$field is required' : null;

  static String? email(String? value) {
    final req = required(value, field: 'Email');
    if (req != null) return req;
    return _emailRegex.hasMatch(value!.trim()) ? null : 'Enter a valid email, e.g. name@example.com';
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(value) || !RegExp(r'\d').hasMatch(value)) {
      return 'Include at least one letter and one number';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    return value == original ? null : 'Passwords don\'t match';
  }

  static String? name(String? value, {String field = 'Name'}) {
    final req = required(value, field: field);
    if (req != null) return req;
    return value!.trim().length < 2 ? '$field is too short' : null;
  }

  /// Child DOB must be in the past and within the 0–8 years scope.
  static String? childDob(DateTime? dob, {DateTime? now}) {
    if (dob == null) return 'Date of birth is required';
    final ref = now ?? DateTime.now();
    if (dob.isAfter(ref)) return 'Date of birth can\'t be in the future';
    final limit = DateTime(ref.year - 9, ref.month, ref.day);
    if (!dob.isAfter(limit)) return 'MindBloom supports children aged 0–8 years';
    return null;
  }
}
