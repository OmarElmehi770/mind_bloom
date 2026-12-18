import 'package:flutter_test/flutter_test.dart';
import 'package:mommies_groub/features/ai_assistant/domain/services/emergency_keyword_detector.dart';

void main() {
  const detector = EmergencyKeywordDetector();

  group('EmergencyKeywordDetector', () {
    test('returns safe for empty string or normal queries', () {
      expect(detector.check('').isEmergency, isFalse);
      expect(detector.check('How do I help him sleep?').isEmergency, isFalse);
      expect(detector.check('He loves playing with blocks').isEmergency, isFalse);
    });

    test('detects choking emergencies', () {
      final res1 = detector.check('Help my baby is choking on a grape!');
      expect(res1.isEmergency, isTrue);
      expect(res1.scenario, EmergencyScenario.choking);

      final res2 = detector.check('He swallowed a coin and can\'t breathe because of food');
      expect(res2.isEmergency, isTrue);
      expect(res2.scenario, EmergencyScenario.choking);
    });

    test('detects seizure and convulsion emergencies', () {
      final res1 = detector.check('My daughter is having a seizure right now');
      expect(res1.isEmergency, isTrue);
      expect(res1.scenario, EmergencyScenario.seizure);

      final res2 = detector.check('She had a sudden convulsion with high fever');
      expect(res2.isEmergency, isTrue);
      expect(res2.scenario, EmergencyScenario.seizure);
    });

    test('detects respiratory distress emergencies', () {
      final res1 = detector.check('My child is not breathing!');
      expect(res1.isEmergency, isTrue);
      expect(res1.scenario, EmergencyScenario.breathing);

      final res2 = detector.check('His blue lips and blue face are scaring me');
      expect(res2.isEmergency, isTrue);
      expect(res2.scenario, EmergencyScenario.breathing);
    });

    test('detects general acute crisis keywords', () {
      final res1 = detector.check('He fell from bed and is completely unresponsive');
      expect(res1.isEmergency, isTrue);
      expect(res1.scenario, EmergencyScenario.general);

      final res2 = detector.check('Severe bleeding from forehead after a fall');
      expect(res2.isEmergency, isTrue);
      expect(res2.scenario, EmergencyScenario.general);
    });

    test('does not false-flag innocent phrases', () {
      final res = detector.check('He was breathing heavily after running in the garden');
      expect(res.isEmergency, isFalse);
    });
  });
}
