/// Lifecycle of a one-shot form submission.
enum SubmitStatus {
  idle,
  submitting,
  success,
  failure;

  bool get isSubmitting => this == SubmitStatus.submitting;
}
