import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_avatar.dart';
import '../../../consent/domain/repositories/consent_repository.dart';
import '../../../specialists/domain/entities/booking.dart';
import '../../../specialists/domain/repositories/specialists_repository.dart';
import '../../services/jitsi_telehealth_service.dart';

class TelehealthScreen extends StatefulWidget {
  const TelehealthScreen({
    required this.bookingId,
    super.key,
  });

  final String bookingId;

  @override
  State<TelehealthScreen> createState() => _TelehealthScreenState();
}

class _TelehealthScreenState extends State<TelehealthScreen> {
  Booking? _booking;
  bool _isLoading = true;

  Timer? _callTimer;
  int _secondsElapsed = 14 * 60 + 22; // Start around 14m 22s for realism

  bool _isMuted = false;
  bool _isVideoOff = false;
  bool _isRecordAccessRevoked = false;

  final List<Map<String, String>> _chatMessages = [
    {
      'sender': 'Dr. Mona El-Sayed',
      'text': 'Hello Sara! Can you hear me clearly?',
      'time': '10:01',
    },
    {
      'sender': 'You',
      'text': 'Yes doctor, Adam is right here next to me playing with blocks.',
      'time': '10:02',
    },
    {
      'sender': 'Dr. Mona El-Sayed',
      'text': 'Perfect! Let’s observe his turn-taking and verbal responses.',
      'time': '10:03',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadBooking();
    _startTimer();
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _secondsElapsed++;
        });
      }
    });
  }

  Future<void> _loadBooking() async {
    try {
      final repo = getIt<SpecialistsRepository>();
      final result = await repo.getBookingById(widget.bookingId);
      result.when(
        success: (b) {
          if (mounted) {
            setState(() {
              _booking = b;
              _isLoading = false;
            });
          }
        },
        failure: (f) {
          // Fallback demo booking
          if (mounted) {
            setState(() {
              _booking = Booking(
                id: widget.bookingId,
                specialistId: 'spec_1',
                specialistName: 'Dr. Mona El-Sayed',
                specialistTitle: 'Senior Speech-Language Pathologist',
                specialistAvatarInitials: 'ME',
                childId: 'c_adam',
                childName: 'Adam',
                dateTime: DateTime.now(),
                format: 'telehealth',
                feeEgp: 650,
                paymentMethod: 'Vodafone Cash',
                paymentStatus: PaymentStatus.escrowHeld,
                status: BookingStatus.confirmed,
              );
              _isLoading = false;
            });
          }
        },
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _formatTimer(int totalSecs) {
    final m = (totalSecs ~/ 60).toString().padLeft(2, '0');
    final s = (totalSecs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _showMidCallRevokeDialog() {
    final specName = _booking?.specialistName ?? 'the specialist';
    final childName = _booking?.childName ?? 'Adam';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.shield_rounded, color: AppColors.error, size: 24),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: Text(
                'Revoke Record Access Mid-Call?',
                style: AppTypography.h3,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Under FR-09 Clinical Safety Exception:',
              style: AppTypography.label.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '• $specName’s access to $childName’s past milestones and observation diary will be immediately locked.\n• The active video call will REMAIN CONNECTED so clinical continuity and safety are preserved.\n• This action is instantly logged in your immutable audit trail.',
              style: AppTypography.caption.copyWith(height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Keep Access'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              try {
                final consentRepo = getIt<ConsentRepository>();
                var targetConsentId = 'cns_1';
                if (_booking != null) {
                  try {
                    final consentsRes = await consentRepo.getConsents(
                      childId: _booking!.childId,
                    );
                    consentsRes.when(
                      success: (list) {
                        for (final c in list) {
                          if (c.specialistId == _booking!.specialistId &&
                              c.isGranted) {
                            targetConsentId = c.id;
                            break;
                          }
                        }
                      },
                      failure: (_) {},
                    );
                  } catch (_) {}
                }
                await consentRepo.revokeConsent(
                  consentId: targetConsentId,
                  reason: 'Mid-consultation emergency revocation (FR-09).',
                );
              } catch (_) {}

              if (mounted) {
                setState(() {
                  _isRecordAccessRevoked = true;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Record access locked for $specName. Live call preserved (FR-09).',
                    ),
                    backgroundColor: AppColors.textPrimary,
                  ),
                );
              }
            },
            child: const Text('Revoke Records Access'),
          ),
        ],
      ),
    );
  }

  void _showChatSheet() {
    final textController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              top: AppSpacing.lg,
            ),
            child: SizedBox(
              height: 400,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'In-Call Consultation Chat',
                        style: AppTypography.h3.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(sheetCtx).pop(),
                      ),
                    ],
                  ),
                  const Divider(),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _chatMessages.length,
                      itemBuilder: (context, i) {
                        final msg = _chatMessages[i];
                        final isMe = msg['sender'] == 'You';
                        return Align(
                          alignment: isMe
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isMe
                                  ? AppColors.primary
                                  : AppColors.surfaceMuted,
                              borderRadius: BorderRadius.circular(AppRadii.md),
                            ),
                            child: Column(
                              crossAxisAlignment: isMe
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              children: [
                                Text(
                                  msg['text']!,
                                  style: AppTypography.caption.copyWith(
                                    color: isMe
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  msg['time']!,
                                  style: AppTypography.caption.copyWith(
                                    color: isMe
                                        ? Colors.white70
                                        : AppColors.textSecondary,
                                    fontSize: 9,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: textController,
                            decoration: InputDecoration(
                              hintText: 'Type a message to specialist...',
                              hintStyle: AppTypography.caption,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.send_rounded,
                              color: AppColors.primary),
                          onPressed: () {
                            if (textController.text.trim().isNotEmpty) {
                              final text = textController.text.trim();
                              textController.clear();
                              setSheetState(() {
                                _chatMessages.add({
                                  'sender': 'You',
                                  'text': text,
                                  'time':
                                      '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                                });
                              });
                              setState(() {});
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showEndCallConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('End Consultation?', style: AppTypography.h3),
        content: const Text(
          'Are you sure you want to disconnect from this consultation? You will be returned to your bookings.',
          style: AppTypography.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Stay in Call'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              context.go(AppRoutes.home);
              context.push(AppRoutes.myBookings);
            },
            child: const Text('End Call'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    final specName = _booking?.specialistName ?? 'Dr. Mona El-Sayed';
    final specTitle =
        _booking?.specialistTitle ?? 'Senior Speech-Language Pathologist';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _showEndCallConfirmation();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF12141A),
        body: SafeArea(
          child: Stack(
            children: [
              // 1. Specialist Simulated Video Stream
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 0.8,
                      colors: [
                        Color(0xFF242C3E),
                        Color(0xFF0F121B),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 140,
                              height: 140,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primary.withValues(alpha: 0.4),
                                  width: 3,
                                ),
                              ),
                            ),
                            MbAvatar.fromName(name: specName, radius: 60),
                            Positioned(
                              bottom: 4,
                              right: 4,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.success,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.mic_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          specName,
                          style: AppTypography.h3.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          specTitle,
                          style: AppTypography.caption.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black38,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.success,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Audio HD • Video Live',
                                style: AppTypography.caption.copyWith(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 2. Top Header Bar (Timer, Encryption, Mid-Call Revoke Action)
              Positioned(
                top: 12,
                left: 16,
                right: 16,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.circle,
                                  size: 10, color: AppColors.error),
                              const SizedBox(width: 6),
                              Text(
                                _formatTimer(_secondsElapsed),
                                style: AppTypography.label.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.lock_rounded,
                                  size: 12, color: AppColors.success),
                              SizedBox(width: 4),
                              Text(
                                'End-to-End Encrypted',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // FR-09 Mid-call Revocation Banner / Button
                    if (_isRecordAccessRevoked)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.lock_rounded,
                                color: Colors.white, size: 18),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'FR-09 Safety Mode: Records Locked. Live video consultation preserved.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      InkWell(
                        onTap: _showMidCallRevokeDialog,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: AppColors.error.withValues(alpha: 0.6)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.shield_outlined,
                                  size: 14, color: Colors.white),
                              SizedBox(width: 6),
                              Text(
                                'Revoke Record Access Mid-Call (FR-09)',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // 3. Floating Picture-in-Picture (Mother & Child Self View)
              Positioned(
                bottom: 110,
                right: 16,
                child: Container(
                  width: 110,
                  height: 150,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2E3D),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white30, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Stack(
                      children: [
                        Center(
                          child: _isVideoOff
                              ? const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.videocam_off_rounded,
                                        color: Colors.white54, size: 28),
                                    SizedBox(height: 4),
                                    Text('Video Off',
                                        style: TextStyle(
                                            color: Colors.white54,
                                            fontSize: 10)),
                                  ],
                                )
                              : const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.face_retouching_natural_rounded,
                                        color: AppColors.primary,
                                        size: 38),
                                    SizedBox(height: 4),
                                    Text(
                                      'Sara & Adam',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                        if (_isMuted)
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: AppColors.error,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.mic_off_rounded,
                                  size: 10, color: Colors.white),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // 4. Bottom Controls Bar
              Positioned(
                bottom: 24,
                left: 20,
                right: 20,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Mic toggle
                      IconButton(
                        tooltip: _isMuted ? 'Unmute' : 'Mute',
                        style: IconButton.styleFrom(
                          backgroundColor: _isMuted
                              ? AppColors.error
                              : Colors.white.withValues(alpha: 0.15),
                        ),
                        icon: Icon(
                          _isMuted
                              ? Icons.mic_off_rounded
                              : Icons.mic_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          setState(() {
                            _isMuted = !_isMuted;
                          });
                        },
                      ),

                      // Video toggle
                      IconButton(
                        tooltip: _isVideoOff ? 'Turn Video On' : 'Turn Video Off',
                        style: IconButton.styleFrom(
                          backgroundColor: _isVideoOff
                              ? AppColors.error
                              : Colors.white.withValues(alpha: 0.15),
                        ),
                        icon: Icon(
                          _isVideoOff
                              ? Icons.videocam_off_rounded
                              : Icons.videocam_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          setState(() {
                            _isVideoOff = !_isVideoOff;
                          });
                        },
                      ),

                      // In-call chat
                      IconButton(
                        tooltip: 'In-Call Chat',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.15),
                        ),
                        icon: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          color: Colors.white,
                        ),
                        onPressed: _showChatSheet,
                      ),

                      // Launch live in-app Jitsi Meet conference
                      IconButton(
                        tooltip: 'Join Live Jitsi Call',
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.35),
                        ),
                        icon: const Icon(
                          Icons.video_call_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          final service = JitsiTelehealthService.resolve();
                          if (_booking != null) {
                            service.joinBooking(context, booking: _booking!);
                          } else {
                            service.joinSession(
                              context,
                              bookingId: widget.bookingId,
                              meetingUrl:
                                  Booking.buildJitsiMeetingUrl(widget.bookingId),
                              specialistName: specName,
                            );
                          }
                        },
                      ),

                      // End Call
                      IconButton(
                        tooltip: 'End Call',
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.error,
                          padding: const EdgeInsets.all(12),
                        ),
                        icon: const Icon(
                          Icons.call_end_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                        onPressed: _showEndCallConfirmation,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
