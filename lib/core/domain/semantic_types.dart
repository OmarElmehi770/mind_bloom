/// Cross-feature semantic types shared by several features and the design
/// system. Pure Dart (no Flutter) so domain layers can depend on them.
library;

/// AI triage outcome (FR-11).
enum TriageLevel {
  green('Guidance'),
  orange('Monitor'),
  red('See a specialist');

  const TriageLevel(this.label);
  final String label;
}

/// Unified calendar entry categories (FR-17).
enum CalendarEntryType {
  appointment('Specialist appointment'),
  aiTask('AI-assigned task'),
  game('Game session'),
  reminder('My reminder');

  const CalendarEntryType(this.label);
  final String label;
}
