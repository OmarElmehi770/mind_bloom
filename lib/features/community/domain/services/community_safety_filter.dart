import '../entities/community_post.dart';

class SafetyFilterResult {
  const SafetyFilterResult({
    required this.status,
    this.reason,
  });

  final PostSafetyStatus status;
  final String? reason;

  bool get isApproved => status == PostSafetyStatus.published;
  bool get isPendingReview => status == PostSafetyStatus.pendingReview;
  bool get isBlocked => status == PostSafetyStatus.blocked;
}

class CommunitySafetyFilter {
  const CommunitySafetyFilter();

  static const List<String> _blockedKeywords = [
    'cure autism with bleach',
    'kill yourself',
    'hate',
    'idiot',
    'scam',
  ];

  static const List<String> _pendingReviewKeywords = [
    'miracle cure',
    'stop meds',
    'stop medication',
    'guaranteed recovery',
    '100% cure',
    'cure adhd instantly',
    'vaccines cause autism',
    'detox heavy metals to cure',
  ];

  static final RegExp _phoneRegex = RegExp(r'\b(01[0-2,5]\d{8}|\+?201[0-2,5]\d{8})\b');

  SafetyFilterResult evaluate({
    required String title,
    required String body,
  }) {
    final combined = '${title.toLowerCase()} ${body.toLowerCase()}';

    // 1. Check for personal phone numbers leak
    if (_phoneRegex.hasMatch(combined)) {
      return const SafetyFilterResult(
        status: PostSafetyStatus.blocked,
        reason:
            'Sharing personal phone numbers or contact details publicly is prohibited to protect family safety.',
      );
    }

    // 2. Check for abusive or severe safety violations
    for (final kw in _blockedKeywords) {
      if (combined.contains(kw)) {
        return const SafetyFilterResult(
          status: PostSafetyStatus.blocked,
          reason:
              'Your post contains prohibited or unsafe content violating MindBloom community safety standards.',
        );
      }
    }

    // 3. Check for unverified medical claims / misinformation (FR-21)
    for (final kw in _pendingReviewKeywords) {
      if (combined.contains(kw)) {
        return SafetyFilterResult(
          status: PostSafetyStatus.pendingReview,
          reason:
              'Your post mentions medical or developmental claims ("$kw"). A licensed specialist moderator will review it within 24 hours before publishing.',
        );
      }
    }

    // Clean post -> approved
    return const SafetyFilterResult(
      status: PostSafetyStatus.published,
      reason: null,
    );
  }
}
