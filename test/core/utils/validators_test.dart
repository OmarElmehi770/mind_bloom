import 'package:flutter_test/flutter_test.dart';
import 'package:mommies_groub/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email validator rejects invalid and accepts valid formats', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('sara@'), isNotNull);
      expect(Validators.email('sara@mindbloom.app'), isNull);
    });

    test('password validator enforces 8+ chars and alpha-numeric requirement', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('short1'), isNotNull);
      expect(Validators.password('allletters'), isNotNull);
      expect(Validators.password('12345678'), isNotNull);
      expect(Validators.password('Bloom2026'), isNull);
    });

    test('confirmPassword validator requires exact match', () {
      expect(Validators.confirmPassword('', 'Bloom2026'), isNotNull);
      expect(Validators.confirmPassword('Mismatch', 'Bloom2026'), isNotNull);
      expect(Validators.confirmPassword('Bloom2026', 'Bloom2026'), isNull);
    });

    test('childDob validator enforces 0–8 years boundary and non-future dates', () {
      final now = DateTime(2026, 11, 19);

      // Null check
      expect(Validators.childDob(null, now: now), isNotNull);

      // Future date check
      final futureDate = DateTime(2026, 12, 1);
      expect(Validators.childDob(futureDate, now: now), contains('future'));

      // Too old check (>8 years)
      final tooOld = DateTime(2015, 1, 1);
      expect(Validators.childDob(tooOld, now: now), contains('0–8 years'));

      // Valid infant / child check
      final validInfant = DateTime(2026, 3, 1);
      expect(Validators.childDob(validInfant, now: now), isNull);

      final validChild = DateTime(2020, 1, 1);
      expect(Validators.childDob(validChild, now: now), isNull);
    });
  });
}
