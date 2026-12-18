import 'package:flutter_test/flutter_test.dart';
import 'package:mommies_groub/core/utils/age_calculator.dart';

void main() {
  group('AgeCalculator', () {
    final fixedNow = DateTime(2026, 11, 19);

    test('ageInMonths calculates exact months accurately', () {
      final infant = DateTime(2026, 8, 19);
      expect(AgeCalculator.ageInMonths(infant, now: fixedNow), 3);

      final toddler = DateTime(2024, 3, 8);
      expect(AgeCalculator.ageInMonths(toddler, now: fixedNow), 32);

      final preschooler = DateTime(2022, 11, 19);
      expect(AgeCalculator.ageInMonths(preschooler, now: fixedNow), 48);
    });

    test('describe formats ages appropriately for parents', () {
      final newborn = DateTime(2026, 11, 15);
      expect(AgeCalculator.describe(newborn, now: fixedNow), '4 days');

      final infant = DateTime(2026, 3, 19);
      expect(AgeCalculator.describe(infant, now: fixedNow), '8 months');

      final exactYears = DateTime(2024, 11, 19);
      expect(AgeCalculator.describe(exactYears, now: fixedNow), '2 yrs');

      final yearsAndMonths = DateTime(2024, 3, 19);
      expect(AgeCalculator.describe(yearsAndMonths, now: fixedNow), '2 yrs 8 mos');
    });

    test('bandFor correctly maps into the 4 MindBloom 0–8 age bands', () {
      // 0–11 months -> infant
      expect(
        AgeCalculator.bandFor(DateTime(2026, 5, 1), now: fixedNow),
        AgeBand.infant,
      );

      // 12–35 months -> toddler
      expect(
        AgeCalculator.bandFor(DateTime(2024, 5, 1), now: fixedNow),
        AgeBand.toddler,
      );

      // 36–59 months -> preschool
      expect(
        AgeCalculator.bandFor(DateTime(2022, 5, 1), now: fixedNow),
        AgeBand.preschool,
      );

      // 60–107 months -> earlySchool
      expect(
        AgeCalculator.bandFor(DateTime(2020, 5, 1), now: fixedNow),
        AgeBand.earlySchool,
      );
    });
  });
}
