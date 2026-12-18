import 'package:equatable/equatable.dart';

class SpecialistSlot extends Equatable {
  const SpecialistSlot({
    required this.id,
    required this.dateTime,
    required this.format,
    this.durationMinutes = 30,
    this.endDateTime,
  });

  final String id;
  final DateTime dateTime;
  final String format; // 'telehealth' | 'in_person' | 'both'
  final int durationMinutes;
  final DateTime? endDateTime;

  bool get isTelehealth => format == 'telehealth' || format == 'both';

  DateTime get resolvedEndTime =>
      endDateTime ?? dateTime.add(Duration(minutes: durationMinutes));

  String get formattedTimeRange =>
      '${formatTime12h(dateTime)} – ${formatTime12h(resolvedEndTime)}';

  static String formatTime12h(DateTime dt) {
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final rawHour = dt.hour % 12;
    final hour = rawHour == 0 ? 12 : rawHour;
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  @override
  List<Object?> get props => [id, dateTime, format, durationMinutes, endDateTime];
}

class SpecialistAvailability extends Equatable {
  const SpecialistAvailability({
    required this.id,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.status,
  });

  final String id;
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final String status;

  bool get isActive => status.toUpperCase() == 'ACTIVE';

  @override
  List<Object?> get props => [id, dayOfWeek, startTime, endTime, status];
}

class SpecialistReview extends Equatable {
  const SpecialistReview({
    required this.id,
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.date,
  });

  final String id;
  final String authorName;
  final double rating;
  final String comment;
  final String date;

  @override
  List<Object?> get props => [id, authorName, rating, comment, date];
}

class Specialist extends Equatable {
  const Specialist({
    required this.id,
    required this.name,
    required this.title,
    required this.specialty,
    required this.rating,
    required this.reviewCount,
    required this.feeEgp,
    required this.isVerified,
    required this.avatarInitials,
    required this.clinicLocation,
    required this.nextAvailable,
    required this.bio,
    required this.languages,
    required this.sessionFormats,
    required this.yearsExperience,
    this.profileImageUrl,
    this.specialties = const [],
    this.availability = const [],
    this.verificationStatus = 'VERIFIED',
    this.availableSlots = const [],
    this.reviews = const [],
  });

  final String id;
  final String name;
  final String title;
  final String specialty;
  final double rating;
  final int reviewCount;
  final int feeEgp;
  final bool isVerified;
  final String avatarInitials;
  final String clinicLocation;
  final String nextAvailable;
  final String bio;
  final List<String> languages;
  final List<String> sessionFormats;
  final int yearsExperience;
  final String? profileImageUrl;
  final List<String> specialties;
  final List<SpecialistAvailability> availability;
  final String verificationStatus;
  final List<SpecialistSlot> availableSlots;
  final List<SpecialistReview> reviews;

  bool get supportsTelehealth => sessionFormats.contains('telehealth');
  bool get supportsInPerson => sessionFormats.contains('in_person');

  @override
  List<Object?> get props => [
        id,
        name,
        title,
        specialty,
        rating,
        reviewCount,
        feeEgp,
        isVerified,
        avatarInitials,
        clinicLocation,
        nextAvailable,
        bio,
        languages,
        sessionFormats,
        yearsExperience,
        profileImageUrl,
        specialties,
        availability,
        verificationStatus,
        availableSlots,
        reviews,
      ];
}
