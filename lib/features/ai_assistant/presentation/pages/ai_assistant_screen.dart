import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_avatar.dart';
import '../../../../core/widgets/mb_badges.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../calendar/presentation/cubit/calendar_cubit.dart';
import '../../../children/domain/entities/child.dart';
import '../../../children/presentation/cubit/children_cubit.dart';
import '../../../children/presentation/cubit/children_state.dart';
import '../../domain/entities/ai_chat_entities.dart';
import '../cubit/ai_assistant_cubit.dart';
import '../cubit/ai_assistant_state.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  int _lastMessageCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initIfReady();
    });
  }

  ChildContext _buildChildContext(Child child) {
    final gender = switch (child.sex) {
      BiologicalSex.male => 'male',
      BiologicalSex.female => 'female',
      BiologicalSex.other => null,
    };
    return ChildContext(
      childId: child.id,
      childName: child.name,
      ageBand: child.ageBand,
      milestonesAchievedCount: 0,
      observationsCount: 0,
      ageMonths: child.ageInMonths.clamp(0, 96),
      gender: gender,
    );
  }

  void _initIfReady() {
    final childrenState = context.read<ChildrenCubit>().state;
    final activeChild =
        childrenState is ChildrenSuccess ? childrenState.activeChild : null;
    if (activeChild != null) {
      context.read<AiAssistantCubit>().initChat(_buildChildContext(activeChild));
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendCurrentMessage(String text) {
    if (text.trim().isEmpty) return;
    final childrenState = context.read<ChildrenCubit>().state;
    final activeChild =
        childrenState is ChildrenSuccess ? childrenState.activeChild : null;
    if (activeChild == null) return;

    context.read<AiAssistantCubit>().sendMessage(
          text: text,
          context: _buildChildContext(activeChild),
        );

    _textController.clear();
    _scrollToBottom();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AiAssistantCubit, AiAssistantState>(
      listener: (context, state) {
        if (state is AiAssistantError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
        if (state is! AiAssistantSuccess) return;

        if (state.emergencyTriggered) {
          final extra = state.emergencyInfo ?? state.emergencyScenario;
          context.read<AiAssistantCubit>().clearEmergency();
          context.push(AppRoutes.emergency, extra: extra);
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
          context.read<AiAssistantCubit>().clearError();
        } else if (state.isTyping) {
          _scrollToBottom();
        }

        if (state.messages.length > _lastMessageCount) {
          _lastMessageCount = state.messages.length;
          final latest = state.messages.last;
          if (!latest.isUser &&
              (latest.monitoringTasks.isNotEmpty ||
                  latest.monitoringPlan != null)) {
            try {
              context.read<CalendarCubit>().loadEvents();
            } catch (_) {}
          }
          _scrollToBottom();
        } else {
          _lastMessageCount = state.messages.length;
        }
      },
      builder: (context, state) {
        final childrenState = context.watch<ChildrenCubit>().state;
        final activeChild =
            childrenState is ChildrenSuccess ? childrenState.activeChild : null;
        if (activeChild != null &&
            (state is AiAssistantInitial ||
                (state is AiAssistantSuccess &&
                    activeChild.id != state.activeChildId))) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              context
                  .read<AiAssistantCubit>()
                  .initChat(_buildChildContext(activeChild));
            }
          });
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            title: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppColors.tertiary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bloom AI',
                        style: AppTypography.h3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Developmental Companion',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton.icon(
                icon: const Icon(Icons.add_comment_outlined, size: 18),
                label: const Text('New Chat'),
                onPressed: activeChild == null
                    ? null
                    : () => context
                        .read<AiAssistantCubit>()
                        .resetChat(_buildChildContext(activeChild)),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                // Child Context Banner
                // if (activeChild != null)
                //   Container(
                //     padding: const EdgeInsets.symmetric(
                //       horizontal: AppSpacing.md,
                //       vertical: 8,
                //     ),
                //     color: AppColors.surface,
                //     child: Row(
                //       children: [
                //         MbAvatar(
                //           initial:
                //               activeChild.name.characters.first.toUpperCase(),
                //           size: 26,
                //           colorIndex: 0,
                //         ),
                //         const SizedBox(width: AppSpacing.xs),
                //         Expanded(
                //           child: Text(
                //             'Active Child Context: ${activeChild.name} (${activeChild.ageBand.displayName})',
                //             style: AppTypography.caption.copyWith(
                //               fontWeight: FontWeight.w700,
                //               color: AppColors.primaryDark,
                //             ),
                //             overflow: TextOverflow.ellipsis,
                //           ),
                //         ),
                //         Container(
                //           padding: const EdgeInsets.symmetric(
                //             horizontal: 6,
                //             vertical: 2,
                //           ),
                //           decoration: BoxDecoration(
                //             color: AppColors.primaryContainer,
                //             borderRadius: BorderRadius.circular(AppRadii.pill),
                //           ),
                //           child: Text(
                //             'Calibrated',
                //             style: AppTypography.caption.copyWith(
                //               fontSize: 10,
                //               fontWeight: FontWeight.w700,
                //               color: AppColors.primaryDark,
                //             ),
                //           ),
                //         ),
                //       ],
                //     ),
                //   ),

                // Persistent statutory disclaimer (FR-12)
                // const Padding(
                //   padding: EdgeInsets.fromLTRB(
                //     AppSpacing.md,
                //     AppSpacing.xs,
                //     AppSpacing.md,
                //     AppSpacing.xs,
                //   ),
                //   child: AiDisclaimerBanner(compact: true),
                // ),

                // // Quick Demo Starter Pills
                // SliverPillBar(
                //   onSelected: _sendCurrentMessage,
                // ),

                // Messages Feed
                Expanded(
                  child: state is AiAssistantLoading
                      ? const Center(child: CircularProgressIndicator())
                      : state is AiAssistantError
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                child: Text(
                                  state.message,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.bodyMedium
                                      .copyWith(color: AppColors.error),
                                ),
                              ),
                            )
                          : state is AiAssistantSuccess
                              ? ListView.builder(
                                  controller: _scrollController,
                                  padding: const EdgeInsets.fromLTRB(
                                    AppSpacing.md,
                                    AppSpacing.sm,
                                    AppSpacing.md,
                                    AppSpacing.md,
                                  ),
                                  itemCount: state.messages.length +
                                      (state.isTyping ? 1 : 0),
                                  itemBuilder: (context, index) {
                                    if (index == state.messages.length &&
                                        state.isTyping) {
                                      return const _TypingIndicatorBubble();
                                    }
                                    final msg = state.messages[index];
                                    return _ChatMessageItem(
                                      message: msg,
                                      onFollowUpTap: _sendCurrentMessage,
                                    );
                                  },
                                )
                              : const SizedBox.shrink(),
                ),

                // Chat Input Bar
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.outline)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                          child:TextField(
                            controller: _textController,
                            minLines: 1,
                            maxLines: 3,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.send, // عشان زرار الكيبورد يفضل يبعت الرسالة
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              hintText: activeChild != null
                                  ? 'Ask about ${activeChild.name}\'s speech, motor, habits...'
                                  : 'Ask Bloom about child development...',
                              hintStyle: AppTypography.bodyMedium
                                  .copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24), // أنسب من pill لما البوكس يكبر لـ 3 سطور
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              filled: true,
                              fillColor: AppColors.surfaceMuted,
                            ),
                            onSubmitted: _sendCurrentMessage,
                          ),),
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () =>
                              _sendCurrentMessage(_textController.text),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class SliverPillBar extends StatelessWidget {
  const SliverPillBar({required this.onSelected, super.key});
  final void Function(String prompt) onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      margin: const EdgeInsets.only(top: 2, bottom: 4),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        children: [
          _DemoPill(
            icon: Icons.check_circle_outline_rounded,
            color: AppColors.triageGreen,
            label: 'Bedtime defiance (Green)',
            prompt:
                'How do I handle bedtime resistance and bedtime tantrums gently?',
            onTap: onSelected,
          ),
          const SizedBox(width: AppSpacing.xs),
          _DemoPill(
            icon: Icons.visibility_outlined,
            color: AppColors.triageOrange,
            label: 'Speech delay at 2y (Orange)',
            prompt:
                'My toddler is 2 years old and only speaks 2 words. Is this a speech delay?',
            onTap: onSelected,
          ),
          const SizedBox(width: AppSpacing.xs),
          _DemoPill(
            icon: Icons.warning_amber_rounded,
            color: AppColors.triageRed,
            label: 'Lost words & eye contact (Red)',
            prompt:
                'He previously said words but suddenly lost skills and stopped talking or looking at me.',
            onTap: onSelected,
          ),
          const SizedBox(width: AppSpacing.xs),
          _DemoPill(
            icon: Icons.emergency_rounded,
            color: AppColors.emergency,
            label: 'Choking Intercept (Emergency)',
            prompt: 'Help my child is choking on food right now!',
            onTap: onSelected,
          ),
        ],
      ),
    );
  }
}

class _DemoPill extends StatelessWidget {
  const _DemoPill({
    required this.icon,
    required this.color,
    required this.label,
    required this.prompt,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String prompt;
  final void Function(String prompt) onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, color: color, size: 14),
      label: Text(
        label,
        style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
      ),
      backgroundColor: AppColors.surface,
      side: BorderSide(color: color.withValues(alpha: 0.4)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      onPressed: () => onTap(prompt),
    );
  }
}

class _TypingIndicatorBubble extends StatelessWidget {
  const _TypingIndicatorBubble();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppColors.tertiary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.lg),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.tertiary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Bloom AI is formulating guidance...',
                  style:
                      AppTypography.caption.copyWith(fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMessageItem extends StatelessWidget {
  const _ChatMessageItem({
    required this.message,
    required this.onFollowUpTap,
  });

  final ChatMessage message;
  final ValueChanged<String> onFollowUpTap;

  static final _arabicRegex = RegExp(r'[\u0600-\u06FF]');

  bool _isRtlText(String text) =>
      message.isRtl || _arabicRegex.hasMatch(text);

  @override
  Widget build(BuildContext context) {
    final rtl = _isRtlText(message.text);

    if (message.isUser) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md, left: 48),
        child: Align(
          alignment: Alignment.centerRight,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadii.lg),
            ),
            child: Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: Text(
                message.text,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      );
    }

    // AI message
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md, right: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppColors.tertiary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (message.showTriageBanner && message.triageLevel != null) ...[
                  TriageBadge(message.triageLevel!),
                  if (message.triageReason != null &&
                      message.triageReason!.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Directionality(
                      textDirection:
                          rtl ? TextDirection.rtl : TextDirection.ltr,
                      child: Text(
                        message.triageReason!,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                ],

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Directionality(
                    textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                    child: Text(
                      message.text,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),

                // Inline Clarifying Questions (Mock fallback)
                if (message.clarifyingQuestions != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  for (final q in message.clarifyingQuestions!)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.help_outline_rounded,
                            size: 14,
                            color: AppColors.tertiary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              q,
                              style: AppTypography.caption
                                  .copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],

                // Inline Green: Suggested Article Card (Mock)
                if (message.suggestedArticle != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  MbCard(
                    color: AppColors.primaryContainer.withValues(alpha: 0.4),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                message.suggestedArticle!.title,
                                style:
                                    AppTypography.label.copyWith(fontSize: 14),
                              ),
                              Text(
                                '${message.suggestedArticle!.category} • ${message.suggestedArticle!.readTimeMinutes} min read',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Inline Monitoring Tasks / Plan Card (Real & Mock)
                if (message.monitoringTasks.isNotEmpty ||
                    message.monitoringPlan != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _MonitoringTasksCard(message: message),
                ],

                // Inline Red: Verified Specialists Cards
                if (message.specialists.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  for (final spec in message.specialists)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: MbCard(
                        color: Colors.white,
                        padding: const EdgeInsets.all(AppSpacing.sm + 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                MbAvatar(
                                  initial: spec.avatarInitials,
                                  size: 36,
                                  colorIndex: 1,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        spec.name,
                                        style: AppTypography.label
                                            .copyWith(fontSize: 14),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        spec.title,
                                        style: AppTypography.caption,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                if (spec.isVerified)
                                  const VerifiedBadge(label: 'Verified'),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: Wrap(
                                    spacing: AppSpacing.sm,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.star_rounded,
                                            size: 16,
                                            color: Color(0xFFF59E0B),
                                          ),
                                          const SizedBox(width: 2),
                                          Text(
                                            '${spec.rating}',
                                            style: AppTypography.caption
                                                .copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        '• ${spec.feeEgp} EGP',
                                        style: AppTypography.caption,
                                      ),
                                      if (spec.city != null)
                                        Text(
                                          '• ${spec.city}',
                                          style: AppTypography.caption,
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],

                // Collapsible RAG Sources
                if (message.sources.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _SourcesAccordion(sources: message.sources),
                ],

                // Tappable Follow-Up Quick-Reply Chips
                if (message.followUpQuestions.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: message.followUpQuestions.map((q) {
                      final qRtl = _arabicRegex.hasMatch(q);
                      return ActionChip(
                        backgroundColor: AppColors.surface,
                        side: const BorderSide(color: AppColors.outline),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        label: Directionality(
                          textDirection:
                              qRtl ? TextDirection.rtl : TextDirection.ltr,
                          child: Text(
                            q,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        onPressed: () => onFollowUpTap(q),
                      );
                    }).toList(),
                  ),
                ],

                // Backend Disclaimer Footer
                if (message.disclaimer != null &&
                    message.disclaimer!.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Directionality(
                    textDirection: _arabicRegex.hasMatch(message.disclaimer!)
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    child: Text(
                      message.disclaimer!,
                      style: AppTypography.caption.copyWith(
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonitoringTasksCard extends StatelessWidget {
  const _MonitoringTasksCard({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final tasks = message.monitoringTasks;
    final legacyPlan = message.monitoringPlan;

    return MbCard(
      color: AppColors.calAiTaskBg,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.calAiTask,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Scheduled into Calendar',
                  style: AppTypography.label.copyWith(
                    color: AppColors.secondaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (tasks.isNotEmpty)
            for (final task in tasks) ...[
              Text(
                '• ${task.title}${task.frequency != null ? ' (${task.frequency})' : ''}',
                style:
                    AppTypography.caption.copyWith(fontWeight: FontWeight.w700),
              ),
              if (task.description.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 10, bottom: 4),
                  child: Text(
                    task.description,
                    style: AppTypography.caption,
                  ),
                ),
            ]
          else if (legacyPlan != null) ...[
            Text(
              '• Task: ${legacyPlan.taskTitle}',
              style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(
              '• Game: ${legacyPlan.gameTitle}',
              style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.secondaryDark,
                side: const BorderSide(color: AppColors.secondaryDark),
              ),
              icon: const Icon(Icons.calendar_month_rounded, size: 16),
              label: const Text('View in Calendar'),
              onPressed: () => context.go(AppRoutes.calendar),
            ),
          ),
        ],
      ),
    );
  }
}

class _SourcesAccordion extends StatelessWidget {
  const _SourcesAccordion({required this.sources});

  final List<AiSourceReference> sources;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.outline),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          childrenPadding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          leading: const Icon(
            Icons.library_books_outlined,
            size: 18,
            color: AppColors.primaryDark,
          ),
          title: Text(
            'Clinical Sources (${sources.length})',
            style: AppTypography.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          children: [
            for (var i = 0; i < sources.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '[${i + 1}] ${sources[i].title}',
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${sources[i].organization}${sources[i].section != null ? ' · ${sources[i].section}' : ''}',
                      style: AppTypography.caption,
                    ),
                    if (sources[i].url.isNotEmpty)
                      Text(
                        sources[i].url,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.primaryDark,
                          decoration: TextDecoration.underline,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
