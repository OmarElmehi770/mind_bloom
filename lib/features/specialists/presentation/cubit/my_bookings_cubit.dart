import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/specialists_repository.dart';
import 'my_bookings_state.dart';

class MyBookingsCubit extends Cubit<MyBookingsState> {
  MyBookingsCubit(this._repository) : super(const MyBookingsState());

  final SpecialistsRepository _repository;

  Future<void> loadBookings({String? childId}) async {
    emit(state.copyWith(status: MyBookingsStatus.loading));

    final result = await _repository.getBookings(childId: childId);

    result.when(
      success: (data) => emit(state.copyWith(
        status: MyBookingsStatus.success,
        bookings: data,
      )),
      failure: (failure) => emit(state.copyWith(
        status: MyBookingsStatus.failure,
        errorMessage: failure.message,
      )),
    );
  }

  void setFilterTab(String tab) {
    emit(state.copyWith(filterTab: tab));
  }

  Future<bool> cancelBooking({
    required String bookingId,
    required String reason,
  }) async {
    emit(state.copyWith(actionBookingId: bookingId));

    final result = await _repository.cancelBooking(
      bookingId: bookingId,
      reason: reason,
    );

    return result.when(
      success: (updated) {
        final updatedList = state.bookings.map((b) {
          return b.id == updated.id ? updated : b;
        }).toList();

        emit(state.copyWith(
          bookings: updatedList,
          actionBookingId: null,
        ));
        return true;
      },
      failure: (failure) {
        emit(state.copyWith(
          errorMessage: failure.message,
          actionBookingId: null,
        ));
        return false;
      },
    );
  }

  Future<bool> submitReview({
    required String bookingId,
    required String specialistId,
    required double rating,
    required String comment,
    required String authorName,
  }) async {
    emit(state.copyWith(actionBookingId: bookingId));

    final result = await _repository.submitReview(
      bookingId: bookingId,
      specialistId: specialistId,
      rating: rating,
      comment: comment,
      authorName: authorName,
    );

    return result.when(
      success: (updated) {
        final updatedList = state.bookings.map((b) {
          return b.id == updated.id ? updated : b;
        }).toList();

        emit(state.copyWith(
          bookings: updatedList,
          actionBookingId: null,
        ));
        return true;
      },
      failure: (failure) {
        emit(state.copyWith(
          errorMessage: failure.message,
          actionBookingId: null,
        ));
        return false;
      },
    );
  }
}
