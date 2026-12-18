import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_logo.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<({String title, String subtitle, IconData icon, Color color, Color bg})> _slides = [
    (
      title: 'Gentle, Science-Backed Growth Tracking',
      subtitle:
          'Monitor milestones, log daily behaviors, and celebrate every unique step of your child\'s early journey (0–8 years).',
      icon: Icons.child_care_rounded,
      color: AppColors.primary,
      bg: AppColors.primaryContainer,
    ),
    (
      title: 'Bloom AI Assistant & Smart Triage',
      subtitle:
          'Ask parenting questions 24/7 with preliminary safety triage and instant emergency intercept protection.',
      icon: Icons.auto_awesome_rounded,
      color: AppColors.tertiary,
      bg: AppColors.tertiaryContainer,
    ),
    (
      title: 'Unified Care, Telehealth & Community',
      subtitle:
          'Seamlessly connect with verified developmental specialists, track appointments, and share stories with fellow mothers.',
      icon: Icons.diversity_1_rounded,
      color: AppColors.secondaryDark,
      bg: AppColors.secondaryContainer,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.lg),
              // App Brand Header
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MbLogo(size: 36),
                  SizedBox(width: AppSpacing.sm),
                  Text(
                    'MindBloom',
                    style: TextStyle(
                      fontFamily: AppTypography.headingFamily,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              // Slides PageView
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemCount: _slides.length,
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            color: slide.bg,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: slide.color.withValues(alpha: 0.2),
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: slide.color.withValues(alpha: 0.15),
                                blurRadius: 30,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Icon(slide.icon, size: 84, color: slide.color),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: AppTypography.h2,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          slide.subtitle,
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyLarge.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              // Page Indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == i ? AppColors.primary : AppColors.outline,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              // Action Buttons
              MbButton(
                label: 'Get Started',
                onPressed: () => context.push(AppRoutes.register),
              ),
              const SizedBox(height: AppSpacing.sm),
              MbButton(
                label: 'I already have an account',
                variant: MbButtonVariant.ghost,
                onPressed: () => context.push(AppRoutes.login),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}
