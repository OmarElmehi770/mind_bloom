/// Child age helpers used for age-band calibration (milestones, games).
abstract final class AgeCalculator {
  /// Whole months between [dob] and [now] (defaults to today).
  static int ageInMonths(DateTime dob, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    var months = (ref.year - dob.year) * 12 + (ref.month - dob.month);
    if (ref.day < dob.day) months -= 1;
    return months < 0 ? 0 : months;
  }

  /// Human-friendly age, e.g. "3 weeks", "8 months", "2 yrs 4 mos".
  static String describe(DateTime dob, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final months = ageInMonths(dob, now: ref);
    if (months < 1) {
      final days = ref.difference(dob).inDays;
      if (days < 14) return '$days ${days == 1 ? 'day' : 'days'}';
      final weeks = days ~/ 7;
      return '$weeks weeks';
    }
    if (months < 24) return '$months ${months == 1 ? 'month' : 'months'}';
    final years = months ~/ 12;
    final rem = months % 12;
    return rem == 0 ? '$years yrs' : '$years yrs $rem mos';
  }

  /// Alias for describe
  static String formatAge(DateTime dob, {DateTime? now}) => describe(dob, now: now);

  /// Developmental age band label used across the app.
  static AgeBand bandFor(DateTime dob, {DateTime? now}) =>
      AgeBand.fromMonths(ageInMonths(dob, now: now));
}

/// Age bands spanning MindBloom's 0–8 years scope.
enum AgeBand {
  infant(0, 11, 'Infant · 0–12 mo'),
  toddler(12, 35, 'Toddler · 1–3 yrs'),
  preschool(36, 59, 'Preschool · 3–5 yrs'),
  earlySchool(60, 107, 'Early school · 5–8 yrs');

  const AgeBand(this.minMonths, this.maxMonths, this.label);

  final int minMonths;
  final int maxMonths;
  final String label;

  String get displayName => label;

  static AgeBand fromMonths(int months) => AgeBand.values.firstWhere(
        (b) => months >= b.minMonths && months <= b.maxMonths,
        orElse: () => months < 0 ? AgeBand.infant : AgeBand.earlySchool,
      );
}
