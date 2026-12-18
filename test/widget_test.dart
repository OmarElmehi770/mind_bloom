import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mommies_groub/core/domain/semantic_types.dart';
import 'package:mommies_groub/core/theme/app_theme.dart';
import 'package:mommies_groub/core/widgets/ai_disclaimer_banner.dart';
import 'package:mommies_groub/core/widgets/mb_avatar.dart';
import 'package:mommies_groub/core/widgets/mb_badges.dart';
import 'package:mommies_groub/core/widgets/mb_button.dart';
import 'package:mommies_groub/core/widgets/mb_logo.dart';
import 'package:mommies_groub/features/onboarding/presentation/pages/welcome_screen.dart';

void main() {
  group('Design System & UI Components', () {
    testWidgets('MbButton renders label and triggers callback on tap', (tester) async {
      var pressed = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: MbButton(
              label: 'Test Button',
              onPressed: () => pressed = true,
            ),
          ),
        ),
      );

      expect(find.text('Test Button'), findsOneWidget);
      await tester.tap(find.text('Test Button'));
      await tester.pumpAndSettle();

      expect(pressed, isTrue);
    });

    testWidgets('Semantic badges render correct labels', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: Column(
              children: [
                TriageBadge(TriageLevel.green),
                TriageBadge(TriageLevel.orange),
                TriageBadge(TriageLevel.red),
                VerifiedBadge(),
                AdminApprovedBadge(),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Guidance'), findsOneWidget);
      expect(find.text('Monitor'), findsOneWidget);
      expect(find.text('See a specialist'), findsOneWidget);
      expect(find.text('Verified Specialist'), findsOneWidget);
      expect(find.text('Admin Approved'), findsOneWidget);
    });

    testWidgets('AI Disclaimer Banner renders statutory notice', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AiDisclaimerBanner(),
          ),
        ),
      );

      expect(find.textContaining('preliminary guidance'), findsOneWidget);
      expect(find.textContaining('not a medical diagnosis'), findsOneWidget);
    });

    testWidgets('MbAvatar renders initial on pastel background', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: MbAvatar(initial: 'A', colorIndex: 0),
          ),
        ),
      );

      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('MbLogo renders brand mark and wordmark', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: MbLogo(showWordmark: true),
          ),
        ),
      );

      expect(find.byType(MbLogo), findsOneWidget);
    });

    testWidgets('WelcomeScreen renders slides and navigation actions', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const WelcomeScreen(),
        ),
      );

      expect(find.text('MindBloom'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
      expect(find.text('I already have an account'), findsOneWidget);
    });
  });
}
