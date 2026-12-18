import 'package:equatable/equatable.dart';
import '../../domain/entities/booking.dart';

enum MyBookingsStatus { initial, loading, success, failure }

class MyBookingsState extends Equatable {
  const MyBookingsState({
    this.status = MyBookingsStatus.initial,
    this.bookings = const [],
    this.filterTab = 'all',
    this.actionBookingId,
    this.errorMessage,
  });

  final MyBookingsStatus status;
  final List<Booking> bookings;
  final String filterTab; // 'all', 'upcoming', 'pendingReschedule', 'completed', 'cancelled'
  final String? actionBookingId;
  final String? errorMessage;

  List<Booking> get upcomingBookings => bookings.where((b) => b.isUpcoming).toList();
  List<Booking> get completedBookings => bookings.where((b) => b.isCompleted).toList();
  List<Booking> get cancelledBookings =>
      bookings.where((b) => b.isCancelled || b.isRejected || b.isNoShow).toList();

  List<Booking> get filteredBookings {
    switch (filterTab) {
      case 'upcoming':
        return upcomingBookings;
      case 'pendingReschedule':
        return bookings.where((b) => b.isPendingReschedule).toList();
      case 'completed':
        return completedBookings;
      case 'cancelled':
        return cancelledBookings;
      case 'all':
      default:
        return bookings;
    }
  }

  MyBookingsState copyWith({
    MyBookingsStatus? status,
    List<Booking>? bookings,
    String? filterTab,
    String? actionBookingId,
    String? errorMessage,
  }) =>
      MyBookingsState(
        status: status ?? this.status,
        bookings: bookings ?? this.bookings,
        filterTab: filterTab ?? this.filterTab,
        actionBookingId: actionBookingId,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        bookings,
        filterTab,
        actionBookingId,
        errorMessage,
      ];
}
