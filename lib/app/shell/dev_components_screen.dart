import 'package:flutter/material.dart';

import '../../core/domain/semantic_types.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/ai_disclaimer_banner.dart';
import '../../core/widgets/mb_avatar.dart';
import '../../core/widgets/mb_badges.dart';
import '../../core/widgets/mb_button.dart';
import '../../core/widgets/mb_card.dart';
import '../../core/widgets/mb_choice_chip.dart';
import '../../core/widgets/mb_logo.dart';
import '../../core/widgets/mb_states.dart';
import '../../core/widgets/mb_text_field.dart';

class DevComponentsScreen extends StatefulWidget {
  const DevComponentsScreen({super.key});

  @override
  State<DevComponentsScreen> createState() => _DevComponentsScreenState();
}

class _DevComponentsScreenState extends State<DevComponentsScreen> {
  bool _chipSelected1 = true;
  bool _chipSelected2 = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Design System Gallery'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo
            const SectionHeader('Logo & Brand Mark'),
            const SizedBox(height: AppSpacing.md),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                MbLogo(size: 48),
                MbLogo(size: 64),
                MbLogo(size: 80, showWordmark: true),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // Color Palette
            const SectionHeader('Palette Tokens'),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ColorSwatch('Primary', AppColors.primary),
                _ColorSwatch('Primary Cont.', AppColors.primaryContainer),
                _ColorSwatch('Secondary', AppColors.secondary),
                _ColorSwatch('Sec. Cont.', AppColors.secondaryContainer),
                _ColorSwatch('Tertiary', AppColors.tertiary),
                _ColorSwatch('Background', AppColors.background),
                _ColorSwatch('Surface Muted', AppColors.surfaceMuted),
                _ColorSwatch('Text Primary', AppColors.textPrimary),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // AI Disclaimer Banner
            const SectionHeader('AI Safety Notice (FR-12, NFR-28)'),
            const SizedBox(height: AppSpacing.sm),
            const AiDisclaimerBanner(),
            const SizedBox(height: AppSpacing.xl),

            // Semantic Badges
            const SectionHeader('Semantic Badges'),
            const SizedBox(height: AppSpacing.sm),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                TriageBadge(TriageLevel.green),
                TriageBadge(TriageLevel.orange),
                TriageBadge(TriageLevel.red),
                VerifiedBadge(),
                AdminApprovedBadge(),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                CalendarTypeBadge(CalendarEntryType.appointment),
                CalendarTypeBadge(CalendarEntryType.aiTask),
                CalendarTypeBadge(CalendarEntryType.game),
                CalendarTypeBadge(CalendarEntryType.reminder),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // Avatars
            const SectionHeader('Child Avatars (0–8 Scope)'),
            const SizedBox(height: AppSpacing.sm),
            const Row(
              children: [
                MbAvatar(initial: 'A', colorIndex: 0, size: 48),
                SizedBox(width: 8),
                MbAvatar(initial: 'L', colorIndex: 1, size: 48),
                SizedBox(width: 8),
                MbAvatar(initial: 'K', colorIndex: 2, size: 48),
                SizedBox(width: 8),
                MbAvatar(initial: 'Y', colorIndex: 3, size: 48),
                SizedBox(width: 8),
                MbAvatar(initial: 'Z', colorIndex: 4, size: 48),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // Choice Chips
            const SectionHeader('Interactive Choice Chips'),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                MbChoiceChip(
                  label: 'Boy',
                  icon: Icons.male_rounded,
                  selected: _chipSelected1,
                  onSelected: (v) => setState(() => _chipSelected1 = v),
                ),
                const SizedBox(width: AppSpacing.md),
                MbChoiceChip(
                  label: 'Girl',
                  icon: Icons.female_rounded,
                  selected: _chipSelected2,
                  onSelected: (v) => setState(() => _chipSelected2 = v),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // Buttons
            const SectionHeader('Buttons & Variants'),
            const SizedBox(height: AppSpacing.sm),
            MbButton(
              label: 'Primary Action',
              icon: Icons.arrow_forward_rounded,
              onPressed: () {},
            ),
            const SizedBox(height: AppSpacing.sm),
            MbButton(
              label: 'Secondary Action',
              variant: MbButtonVariant.secondary,
              onPressed: () {},
            ),
            const SizedBox(height: AppSpacing.sm),
            MbButton(
              label: 'Outline Action',
              variant: MbButtonVariant.outline,
              onPressed: () {},
            ),
            const SizedBox(height: AppSpacing.sm),
            MbButton(
              label: 'Danger Action',
              variant: MbButtonVariant.danger,
              onPressed: () {},
            ),
            const SizedBox(height: AppSpacing.sm),
            MbButton(
              label: 'Loading Button',
              isLoading: true,
              onPressed: () {},
            ),
            const SizedBox(height: AppSpacing.xl),

            // Cards
            const SectionHeader('Cards & Containers'),
            const SizedBox(height: AppSpacing.sm),
            MbCard(
              child: Row(
                children: [
                  const Icon(Icons.star_rounded, color: AppColors.secondaryDark, size: 28),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Elevated Surface Card', style: AppTypography.h3),
                        Text(
                          'Soft warm shadow with 20px rounded corners.',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Text Inputs
            const SectionHeader('Text Fields & Form Labels'),
            const SizedBox(height: AppSpacing.sm),
            const MbTextField(
              label: 'Standard Input',
              hint: 'Placeholder text',
              isRequired: true,
            ),
            const SizedBox(height: AppSpacing.md),
            const MbTextField(
              label: 'Password Input',
              hint: '••••••••',
              isPassword: true,
              isRequired: true,
            ),
            const SizedBox(height: AppSpacing.xl),

            // States
            const SectionHeader('State Views & Shimmers'),
            const SizedBox(height: AppSpacing.sm),
            const ShimmerBox(height: 72),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch(this.name, this.color);
  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outline),
      ),
      child: Text(
        name,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color.computeLuminance() > 0.5 ? AppColors.textPrimary : Colors.white,
        ),
      ),
    );
  }
}
