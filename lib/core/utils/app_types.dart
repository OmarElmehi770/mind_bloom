/// Cross-feature semantic types, form status, and error helpers.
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

/// Lifecycle of a one-shot form submission.
enum SubmitStatus {
  idle,
  submitting,
  success,
  failure;

  bool get isSubmitting => this == SubmitStatus.submitting;
}

/// Formats thrown exceptions into a clean user-facing message.
String cleanErrorMessage(Object error) {
  final raw = error.toString().trim();
  const prefix = 'Exception: ';
  final msg = raw.startsWith(prefix) ? raw.substring(prefix.length).trim() : raw;
  return msg.isEmpty ? 'Something went wrong. Please try again.' : msg;
}

/// Returns true when [error] looks like a connectivity/timeout failure.
bool isNetworkError(Object error) {
  final msg = error.toString().toLowerCase();
  return msg.contains('unable to connect') ||
      msg.contains('cannot reach') ||
      msg.contains('socketexception') ||
      msg.contains('timed out') ||
      msg.contains('failed host lookup') ||
      msg.contains('network is unreachable');
}
