import 'package:equatable/equatable.dart';
import '../../domain/entities/booking.dart';
import '../../domain/entities/specialist.dart';

enum BookingFlowStatus { initial, submitting, success, failure }

class BookingFlowState extends Equatable {
  const BookingFlowState({
    this.status = BookingFlowStatus.initial,
    this.specialist,
    this.childId,
    this.childName,
    this.slot,
    this.format = 'telehealth',
    this.consentGranted = true,
    this.consentScope = const {'milestones', 'diary', 'assessments'},
    this.paymentMethod = 'Vodafone Cash',
    this.paymentAccount = '',
    this.createdBooking,
    this.errorMessage,
  });

  final BookingFlowStatus status;
  final Specialist? specialist;
  final String? childId;
  final String? childName;
  final SpecialistSlot? slot;
  final String format; // 'telehealth' | 'in_person'
  final bool consentGranted;
  final Set<String> consentScope;
  final String paymentMethod; // 'Vodafone Cash', 'InstaPay', 'Credit Card'
  final String paymentAccount;
  final Booking? createdBooking;
  final String? errorMessage;

  bool get canProceedToConsent =>
      specialist != null && childId != null && slot != null;

  bool get canProceedToPayment => canProceedToConsent;

  bool get canConfirmBooking =>
      canProceedToPayment && paymentMethod.isNotEmpty;

  BookingFlowState copyWith({
    BookingFlowStatus? status,
    Specialist? specialist,
    String? childId,
    String? childName,
    SpecialistSlot? slot,
    String? format,
    bool? consentGranted,
    Set<String>? consentScope,
    String? paymentMethod,
    String? paymentAccount,
    Booking? createdBooking,
    String? errorMessage,
  }) =>
      BookingFlowState(
        status: status ?? this.status,
        specialist: specialist ?? this.specialist,
        childId: childId ?? this.childId,
        childName: childName ?? this.childName,
        slot: slot ?? this.slot,
        format: format ?? this.format,
        consentGranted: consentGranted ?? this.consentGranted,
        consentScope: consentScope ?? this.consentScope,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        paymentAccount: paymentAccount ?? this.paymentAccount,
        createdBooking: createdBooking ?? this.createdBooking,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        specialist,
        childId,
        childName,
        slot,
        format,
        consentGranted,
        consentScope,
        paymentMethod,
        paymentAccount,
        createdBooking,
        errorMessage,
      ];
}
