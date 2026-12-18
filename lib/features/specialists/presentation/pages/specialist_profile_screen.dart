import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_avatar.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../domain/entities/specialist.dart';
import '../../domain/repositories/specialists_repository.dart';

class SpecialistProfileScreen extends StatefulWidget {
  const SpecialistProfileScreen({
    required this.specialistId,
    super.key,
  });

  final String specialistId;

  @override
  State<SpecialistProfileScreen> createState() =>
      _SpecialistProfileScreenState();
}

class _SpecialistProfileScreenState extends State<SpecialistProfileScreen> {
  Specialist? _specialist;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSpecialist();
  }

  Future<void> _loadSpecialist() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final repo = getIt<SpecialistsRepository>();
    final result = await repo.getSpecialistById(widget.specialistId);

    result.when(
      success: (data) {
        if (mounted) {
          setState(() {
            _specialist = data;
            _isLoading = false;
          });
        }
      },
      failure: (failure) {
        if (mounted) {
          setState(() {
            _error = failure.message;
            _isLoading = false;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_error != null || _specialist == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Specialist Profile')),
        body: Center(
          child: ErrorView(
            message: _error ?? 'Specialist not found',
            onRetry: _loadSpecialist,
          ),
        ),
      );
    }

    final s = _specialist!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(s.name),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${s.feeEgp} EGP',
                    style: AppTypography.h2.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    'Per 45-min session',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: MbButton.primary(
                  label: 'Book Consultation',
                  onPressed: () =>
                      context.push('/specialists/${s.id}/book/slots'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          _buildHeader(s),
          const SizedBox(height: AppSpacing.lg),
          _buildQuickStats(s),
          const SizedBox(height: AppSpacing.lg),
          _buildBioCard(s),
          const SizedBox(height: AppSpacing.lg),
          _buildSlotsCard(s),
          const SizedBox(height: AppSpacing.lg),
          _buildReviewsCard(s),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Widget _buildHeader(Specialist s) {
    return MbCard(
      child: Column(
        children: [
          MbAvatar.fromName(
            name: s.name,
            radius: 36,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  s.name,
                  style: AppTypography.h2,
                  textAlign: TextAlign.center,
                ),
              ),
              if (s.isVerified) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.verified_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            s.title,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              s.specialty,
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.primaryDark,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on_outlined,
                  size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                s.clinicLocation,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(Specialist s) {
    return Row(
      children: [
        _buildStatTile(
          icon: Icons.star_rounded,
          iconColor: const Color(0xFFF59E0B),
          value: s.rating.toStringAsFixed(1),
          label: '${s.reviewCount} Reviews',
        ),
        const SizedBox(width: AppSpacing.sm),
        _buildStatTile(
          icon: Icons.workspace_premium_outlined,
          iconColor: AppColors.primary,
          value: '${s.yearsExperience}+ yrs',
          label: 'Experience',
        ),
        const SizedBox(width: AppSpacing.sm),
        _buildStatTile(
          icon: Icons.language_rounded,
          iconColor: AppColors.secondaryDark,
          value: s.languages.join(', '),
          label: 'Languages',
        ),
      ],
    );
  }

  Widget _buildStatTile({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: AppColors.outline),
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(height: 4),
            Text(
              value,
              style: AppTypography.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                fontSize: 10,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBioCard(Specialist s) {
    return MbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('About the Specialist', style: AppTypography.h3),
          const SizedBox(height: AppSpacing.sm),
          Text(
            s.bio,
            style: AppTypography.body.copyWith(
              color: AppColors.textPrimary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.sm),
          const Text('Session Formats:', style: AppTypography.label),
          const SizedBox(height: 6),
          Row(
            children: [
              if (s.sessionFormats.contains('telehealth')) ...[
                const Icon(Icons.videocam_outlined,
                    size: 18, color: AppColors.primary),
                const SizedBox(width: 6),
                const Text('Video Telehealth (Encrypted)',
                    style: AppTypography.caption),
                const SizedBox(width: 16),
              ],
              if (s.sessionFormats.contains('in_person')) ...[
                const Icon(Icons.apartment_rounded,
                    size: 18, color: AppColors.secondaryDark),
                const SizedBox(width: 6),
                const Text('In-Person Clinic', style: AppTypography.caption),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSlotsCard(Specialist s) {
    return MbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Upcoming Availability', style: AppTypography.h3),
              Text(
                'Next: ${s.nextAvailable}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (s.availableSlots.isEmpty)
            Text('No slots available currently.',
                style: AppTypography.body.copyWith(color: AppColors.textSecondary))
          else ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: s.availableSlots.take(8).map((slot) {
                final dt = slot.dateTime;
                final dateStr =
                    '${dt.month}/${dt.day} • ${slot.formattedTimeRange}';
                return InkWell(
                  onTap: () =>
                      context.push('/specialists/${s.id}/book/slots'),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          slot.format == 'in_person'
                              ? Icons.apartment_rounded
                              : Icons.videocam_outlined,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          dateStr,
                          style: AppTypography.caption.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            if (s.availableSlots.length > 8) ...[
              const SizedBox(height: 8),
              Text(
                '+${s.availableSlots.length - 8} more available slots inside booking',
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildReviewsCard(Specialist s) {
    return MbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Verified Patient Reviews', style: AppTypography.h3),
              Row(
                children: [
                  const Icon(Icons.star_rounded,
                      size: 18, color: Color(0xFFF59E0B)),
                  const SizedBox(width: 4),
                  Text(
                    '${s.rating.toStringAsFixed(1)} (${s.reviews.length})',
                    style: AppTypography.label,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (s.reviews.isEmpty)
            Text('No reviews yet. Be the first to leave feedback!',
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary))
          else
            ...s.reviews.map((r) => Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  padding: const EdgeInsets.all(AppSpacing.sm + 2),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            r.authorName,
                            style: AppTypography.label,
                          ),
                          Row(
                            children: [
                              ...List.generate(
                                5,
                                (i) => Icon(
                                  i < r.rating.floor()
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  size: 14,
                                  color: const Color(0xFFF59E0B),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                r.date,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        r.comment,
                        style: AppTypography.body.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }
}
