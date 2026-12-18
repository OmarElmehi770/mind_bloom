import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/specialist.dart';
import '../../domain/repositories/specialists_repository.dart';
import 'booking_flow_state.dart';

class BookingFlowCubit extends Cubit<BookingFlowState> {
  BookingFlowCubit(this._repository) : super(const BookingFlowState());

  final SpecialistsRepository _repository;

  void init(
    Specialist specialist, {
    String? childId,
    String? childName,
    SpecialistSlot? slot,
    String? format,
  }) {
    emit(BookingFlowState(
      specialist: specialist,
      childId: childId,
      childName: childName,
      slot: slot ?? (specialist.availableSlots.isNotEmpty ? specialist.availableSlots.first : null),
      format: format ?? (specialist.sessionFormats.isNotEmpty ? specialist.sessionFormats.first : 'telehealth'),
    ));
  }

  void selectChild(String childId, String childName) {
    emit(state.copyWith(
      childId: childId,
      childName: childName,
    ));
  }

  void selectSlot(SpecialistSlot slot) {
    emit(state.copyWith(slot: slot));
  }

  void selectFormat(String format) {
    emit(state.copyWith(format: format));
  }

  void setConsentGranted(bool granted) {
    emit(state.copyWith(consentGranted: granted));
  }

  void toggleConsentScopeItem(String item) {
    final updated = Set<String>.from(state.consentScope);
    if (updated.contains(item)) {
      updated.remove(item);
    } else {
      updated.add(item);
    }
    emit(state.copyWith(consentScope: updated));
  }

  void setPaymentMethod(String method) {
    emit(state.copyWith(paymentMethod: method));
  }

  void setPaymentAccount(String account) {
    emit(state.copyWith(paymentAccount: account));
  }

  Future<bool> confirmBooking() async {
    if (!state.canConfirmBooking) return false;

    emit(state.copyWith(status: BookingFlowStatus.submitting));

    final params = CreateBookingParams(
      specialist: state.specialist!,
      childId: state.childId!,
      childName: state.childName!,
      slot: state.slot!,
      format: state.format,
      paymentMethod: state.paymentMethod,
      consentGranted: state.consentGranted,
      consentScope: state.consentScope,
    );

    final result = await _repository.createBooking(params);

    return result.when(
      success: (booking) {
        emit(state.copyWith(
          status: BookingFlowStatus.success,
          createdBooking: booking,
        ));
        return true;
      },
      failure: (failure) {
        emit(state.copyWith(
          status: BookingFlowStatus.failure,
          errorMessage: failure.message,
        ));
        return false;
      },
    );
  }
}
