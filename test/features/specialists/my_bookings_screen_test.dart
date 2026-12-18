import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/features/specialists/domain/entities/booking.dart';
import 'package:mommies_groub/features/specialists/domain/entities/specialist.dart';
import 'package:mommies_groub/features/specialists/domain/repositories/specialists_repository.dart';
import 'package:mommies_groub/features/specialists/presentation/cubit/my_bookings_cubit.dart';
import 'package:mommies_groub/features/specialists/presentation/pages/my_bookings_screen.dart';

class _StubSpecialistsRepository implements SpecialistsRepository {
  _StubSpecialistsRepository(this.bookings);

  final List<Booking> bookings;

  @override
  Future<Result<List<Booking>>> getBookings({String? childId}) async =>
      Ok(bookings);

  @override
  Future<Result<Booking>> cancelBooking({
    required String bookingId,
    required String reason,
  }) =>
      throw UnimplementedError();

  @override
  Future<Result<Booking>> createBooking(CreateBookingParams params) =>
      throw UnimplementedError();

  @override
  Future<Result<Booking>> getBookingById(String id) =>
      throw UnimplementedError();

  @override
  Future<Result<Specialist>> getSpecialistById(String id) =>
      throw UnimplementedError();

  @override
  Future<Result<List<Specialist>>> getSpecialists({
    String? query,
    String? specialty,
    String? format,
    double? maxFee,
  }) =>
      throw UnimplementedError();

  @override
  Future<Result<Booking>> submitReview({
    required String bookingId,
    required String specialistId,
    required double rating,
    required String comment,
    required String authorName,
  }) =>
      throw UnimplementedError();
}

Booking _makeBooking({
  required String id,
  required BookingStatus status,
  String? completionNote,
}) {
  return Booking(
    id: id,
    specialistId: 'spec-1',
    specialistName: 'Dr. Ahmed Fathy',
    specialistTitle: 'Pediatric Psychology',
    specialistAvatarInitials: 'AF',
    childId: 'child-1',
    childName: 'Liam Bennett',
    dateTime: DateTime(2026, 11, 23, 12, 25),
    format: 'telehealth',
    feeEgp: 330,
    paymentMethod: 'EGP Escrow',
    paymentStatus: status == BookingStatus.completed
        ? PaymentStatus.released
        : PaymentStatus.escrowHeld,
    status: status,
    completionNote: completionNote,
  );
}

Widget _buildTestSubject(List<Booking> bookings) {
  final repo = _StubSpecialistsRepository(bookings);
  return MaterialApp(
    home: BlocProvider<MyBookingsCubit>(
      create: (_) => MyBookingsCubit(repo),
      child: const MyBookingsScreen(),
    ),
  );
}

void main() {
  testWidgets('shows View Notes button only for completed bookings', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestSubject([
        _makeBooking(
          id: 'upcoming-1',
          status: BookingStatus.confirmed,
          completionNote: 'Should not show button',
        ),
        _makeBooking(
          id: 'completed-1',
          status: BookingStatus.completed,
          completionNote: 'Session 1 achieved target goals',
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('View Notes'), findsOneWidget);
  });

  testWidgets('tapping View Notes opens dialog with English session notes', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestSubject([
        _makeBooking(
          id: 'completed-1',
          status: BookingStatus.completed,
          completionNote: 'Session 1 achieved target goals',
        ),
      ]),
    );
    await tester.pumpAndSettle();

    final completedTab = find.text('Completed').first;
    await tester.ensureVisible(completedTab);
    await tester.tap(completedTab);
    await tester.pumpAndSettle();

    await tester.tap(find.text('View Notes'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Session Notes'), findsOneWidget);
    expect(find.text('Session 1 achieved target goals'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('displays Arabic session notes with RTL text direction', (
    tester,
  ) async {
    const arabicNote = 'يبسيشبييب';
    await tester.pumpWidget(
      _buildTestSubject([
        _makeBooking(
          id: 'completed-ar',
          status: BookingStatus.completed,
          completionNote: arabicNote,
        ),
      ]),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('View Notes'));
    await tester.pumpAndSettle();

    final noteFinder = find.text(arabicNote);
    expect(noteFinder, findsOneWidget);

    final directionality = tester.widget<Directionality>(
      find.ancestor(of: noteFinder, matching: find.byType(Directionality)).first,
    );
    expect(directionality.textDirection, TextDirection.rtl);
  });

  testWidgets('shows fallback message when completionNote is null', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestSubject([
        _makeBooking(
          id: 'completed-empty',
          status: BookingStatus.completed,
        ),
      ]),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('View Notes'));
    await tester.pumpAndSettle();

    expect(
      find.text('No session notes have been added for this consultation yet.'),
      findsOneWidget,
    );
  });
}
