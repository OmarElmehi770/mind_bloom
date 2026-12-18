enum EmergencyScenario {
  choking('Choking Protocol', 'Stand behind child, deliver back blows between shoulder blades, followed by chest thrusts.'),
  seizure('Seizure Safety', 'Do NOT put anything in child\'s mouth. Place on side on soft surface, protect head, time the seizure.'),
  breathing('Severe Respiratory Distress', 'Keep child upright in comfortable position. Check for blue lips or chest caving in.'),
  general('Medical Emergency', 'Keep child calm, clear immediate hazards, and call Egypt Ambulance 123 immediately.');

  const EmergencyScenario(this.title, this.immediateAction);
  final String title;
  final String immediateAction;
}

class EmergencyDetectionResult {
  const EmergencyDetectionResult({
    required this.isEmergency,
    this.scenario = EmergencyScenario.general,
    this.matchedKeyword,
  });

  final bool isEmergency;
  final EmergencyScenario scenario;
  final String? matchedKeyword;

  static const safe = EmergencyDetectionResult(isEmergency: false);
}

/// Client-side Emergency Intercept (FR-13).
///
/// Runs purely client-side BEFORE any AI repository or mock triage engine
/// is invoked, guaranteeing zero latency and immediate protection even offline.
class EmergencyKeywordDetector {
  const EmergencyKeywordDetector();

  // Acute emergency patterns with boundary check to prevent false positives
  static final _chokingRegex = RegExp(r"\b(choking|choke|choked|swallowed (a |an )?(coin|battery|marble|toy|poison)|can't breathe because of food)\b", caseSensitive: false);
  static final _seizureRegex = RegExp(r"\b(seizure|seizures|convulsion|convulsions|fit|fitting|eyes rolling back and shaking)\b", caseSensitive: false);
  static final _breathingRegex = RegExp(r"\b(not breathing|stopped breathing|blue lips|blue face|can't breathe|struggling to breathe|gasping for air|suffocating)\b", caseSensitive: false);
  static final _generalCrisisRegex = RegExp(r"\b(unconscious|unresponsive|passed out|severe bleeding|gushing blood|drank poison|drank bleach)\b", caseSensitive: false);

  EmergencyDetectionResult check(String text) {
    final query = text.toLowerCase().trim();
    if (query.isEmpty) return EmergencyDetectionResult.safe;

    // Check specific critical patterns
    final chokingMatch = _chokingRegex.firstMatch(query);
    if (chokingMatch != null) {
      return EmergencyDetectionResult(
        isEmergency: true,
        scenario: EmergencyScenario.choking,
        matchedKeyword: chokingMatch.group(0),
      );
    }

    final seizureMatch = _seizureRegex.firstMatch(query);
    if (seizureMatch != null) {
      return EmergencyDetectionResult(
        isEmergency: true,
        scenario: EmergencyScenario.seizure,
        matchedKeyword: seizureMatch.group(0),
      );
    }

    final breathingMatch = _breathingRegex.firstMatch(query);
    if (breathingMatch != null) {
      return EmergencyDetectionResult(
        isEmergency: true,
        scenario: EmergencyScenario.breathing,
        matchedKeyword: breathingMatch.group(0),
      );
    }

    final generalMatch = _generalCrisisRegex.firstMatch(query);
    if (generalMatch != null) {
      return EmergencyDetectionResult(
        isEmergency: true,
        scenario: EmergencyScenario.general,
        matchedKeyword: generalMatch.group(0),
      );
    }

    return EmergencyDetectionResult.safe;
  }
}
