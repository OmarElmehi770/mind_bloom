import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../domain/entities/ai_chat_entities.dart';
import '../../domain/services/emergency_keyword_detector.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({
    super.key,
    this.initialScenario = EmergencyScenario.general,
    this.emergencyInfo,
  });

  final EmergencyScenario initialScenario;
  final AiEmergencyInfo? emergencyInfo;

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  bool get _hasDynamicAiProtocol =>
      widget.emergencyInfo != null &&
      widget.emergencyInfo!.firstAidSteps.isNotEmpty;

  String get _emergencyNumber {
    final n = widget.emergencyInfo?.emergencyNumber.trim();
    return (n != null && n.isNotEmpty) ? n : '123';
  }

  @override
  void initState() {
    super.initState();
    final baseIndex = switch (widget.initialScenario) {
      EmergencyScenario.choking => 0,
      EmergencyScenario.seizure => 1,
      EmergencyScenario.breathing => 2,
      EmergencyScenario.general => 0,
    };
    _tabController = TabController(
      length: _hasDynamicAiProtocol ? 4 : 3,
      vsync: this,
      initialIndex: _hasDynamicAiProtocol ? 0 : baseIndex,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _callAmbulance(BuildContext context) {
    final number = _emergencyNumber;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.phone_in_talk_rounded,
              color: AppColors.emergency,
              size: 28,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text('Dial $number?'),
          ],
        ),
        content: Text(
          'Connecting to Egypt Emergency Medical Ambulance ($number). Confirm to proceed with emergency dispatch call.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.emergency,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Simulating emergency call to Egypt Ambulance ($number)...',
                  ),
                  backgroundColor: AppColors.emergency,
                  duration: const Duration(seconds: 4),
                ),
              );
            },
            child: Text('Call $number Now'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final number = _emergencyNumber;
    return Scaffold(
      backgroundColor: const Color(0xFFFDF2F2),
      appBar: AppBar(
        backgroundColor: AppColors.emergency,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'EMERGENCY INTERCEPT ($number)',
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              color: AppColors.emergency,
              child: Column(
                children: [
                  const Text(
                    'IF YOUR CHILD IS UNRESPONSIVE OR IN ACUTE DISTRESS:',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.emergency,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.md),
                        ),
                      ),
                      icon: const Icon(
                        Icons.phone_rounded,
                        size: 28,
                        color: AppColors.emergency,
                      ),
                      label: Text(
                        'CALL EGYPT AMBULANCE $number',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      onPressed: () => _callAmbulance(context),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Egypt Poison Control: 02-24346127 / 02-23640402',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
            ),

            Container(
              color: Colors.white,
              child: TabBar(
                controller: _tabController,
                isScrollable: _hasDynamicAiProtocol,
                labelColor: AppColors.emergency,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.emergency,
                indicatorWeight: 3,
                tabs: [
                  if (_hasDynamicAiProtocol) const Tab(text: 'Immediate Aid'),
                  const Tab(text: 'Choking'),
                  const Tab(text: 'Seizure'),
                  const Tab(text: 'Breathing'),
                ],
              ),
            ),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  if (_hasDynamicAiProtocol)
                    _ProtocolTab(
                      title: widget.emergencyInfo!.title,
                      warning: widget.emergencyInfo!.message,
                      steps: widget.emergencyInfo!.firstAidSteps,
                      isRtl: RegExp(r'[\u0600-\u06FF]').hasMatch(
                        widget.emergencyInfo!.message +
                            widget.emergencyInfo!.firstAidSteps.join(' '),
                      ),
                    ),
                  _ProtocolTab(
                    title: 'Choking First-Aid Protocol (Under 8 Years)',
                    warning: 'Do NOT perform a blind finger sweep — this can push the object deeper.',
                    steps: const [
                      'Assess Coughing: If the child can cough forcefully or vocalize, encourage them to cough. Do not intervene yet.',
                      '5 Sharp Back Blows: Lean child forward over your forearm/knee. Use the heel of your hand to deliver up to 5 firm blows between shoulder blades.',
                      '5 Chest Thrusts: Turn child facing up. Place 2 fingers (infant) or heel of hand (child) on lower half of breastbone. Give 5 rapid inward compressions.',
                      'Repeat: Continue alternating 5 back blows and 5 chest thrusts until the object pops out or the child breathes.',
                      'If Unresponsive: Immediately start CPR and ensure 123 has been dispatched.',
                    ],
                  ),
                  _ProtocolTab(
                    title: 'Seizure & Convulsion Safety',
                    warning: 'Do NOT restrain the child and NEVER put any object or fingers in their mouth.',
                    steps: const [
                      'Stay Calm & Time It: Check your watch. Note start time and duration.',
                      'Protect from Injury: Gently ease child onto the floor. Move away sharp objects, hard edges, and furniture.',
                      'Recovery Position: Once shaking eases, gently roll child onto their side so fluids can drain from mouth and airway stays open.',
                      'Do NOT Restrain: Do not try to hold child still or hold their tongue (they cannot swallow their tongue).',
                      'When to Call 123: If seizure lasts longer than 3 minutes, if difficulty breathing persists, or if this is their first seizure.',
                    ],
                  ),
                  _ProtocolTab(
                    title: 'Severe Respiratory Distress',
                    warning: 'Blue lips, caving chest, or extreme lethargy requires instant emergency room transport.',
                    steps: const [
                      'Position Comfortably: Keep child seated upright. Never force a struggling child to lie down flat.',
                      'Loosen Tight Clothes: Unbutton shirts, remove bibs, and ensure fresh air ventilation.',
                      'Check Red Flags: Look at the neck and ribs. If skin is sucking inward with each breath (retractions) or nostrils are flaring, airway is compromised.',
                      'Check Skin Tone: Inspect lips, tongue, and nail beds for bluish or gray tint.',
                      'Immediate 123 Transport: If child cannot speak/cry or appears sleepy/confused, transport to nearest ER immediately.',
                    ],
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SizedBox(
                width: double.infinity,
                child: MbButton(
                  label: 'I Understand • Return to Chat',
                  onPressed: () => context.pop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProtocolTab extends StatelessWidget {
  const _ProtocolTab({
    required this.title,
    required this.warning,
    required this.steps,
    this.isRtl = false,
  });

  final String title;
  final String warning;
  final List<String> steps;
  final bool isRtl;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            title,
            style: AppTypography.h3.copyWith(color: AppColors.emergency),
          ),
          const SizedBox(height: AppSpacing.sm),

          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: const Color(0xFFFDE8E8),
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(color: const Color(0xFFF8B4B4)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.emergency,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    warning,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.emergency,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          for (var i = 0; i < steps.length; i++) ...[
            MbCard(
              color: Colors.white,
              padding: const EdgeInsets.all(AppSpacing.sm + 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(
                      color: AppColors.emergency,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      steps[i],
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        ],
      ),
    );
  }
}
