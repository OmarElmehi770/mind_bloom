import '../../domain/entities/specialist.dart';

class SpecialistSlotModel {
  const SpecialistSlotModel({
    required this.id,
    required this.dateTime,
    required this.format,
    this.durationMinutes = 30,
    this.endDateTime,
  });

  factory SpecialistSlotModel.fromJson(Map<String, dynamic> json) => SpecialistSlotModel(
        id: json['id'] as String,
        dateTime: DateTime.parse((json['startAt'] ?? json['dateTime']) as String),
        format: (json['format'] as String?) ?? 'both',
        durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 30,
        endDateTime: json['endAt'] != null
            ? DateTime.tryParse(json['endAt'] as String)
            : null,
      );

  final String id;
  final DateTime dateTime;
  final String format;
  final int durationMinutes;
  final DateTime? endDateTime;

  Map<String, dynamic> toJson() => {
        'id': id,
        'dateTime': dateTime.toIso8601String(),
        'endAt': ?endDateTime?.toIso8601String(),
        'format': format,
        'durationMinutes': durationMinutes,
      };

  SpecialistSlot toEntity() => SpecialistSlot(
        id: id,
        dateTime: dateTime,
        format: format,
        durationMinutes: durationMinutes,
        endDateTime: endDateTime,
      );
}

class SpecialistAvailabilityModel {
  const SpecialistAvailabilityModel({
    required this.id,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.status,
  });

  factory SpecialistAvailabilityModel.fromJson(Map<String, dynamic> json) =>
      SpecialistAvailabilityModel(
        id: json['id'] as String,
        dayOfWeek: (json['dayOfWeek'] as num).toInt(),
        startTime: json['startTime'] as String,
        endTime: json['endTime'] as String,
        status: (json['status'] as String?) ?? 'ACTIVE',
      );

  final String id;
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'dayOfWeek': dayOfWeek,
        'startTime': startTime,
        'endTime': endTime,
        'status': status,
      };

  SpecialistAvailability toEntity() => SpecialistAvailability(
        id: id,
        dayOfWeek: dayOfWeek,
        startTime: startTime,
        endTime: endTime,
        status: status,
      );
}

class SpecialistReviewModel {
  const SpecialistReviewModel({
    required this.id,
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.date,
  });

  factory SpecialistReviewModel.fromJson(Map<String, dynamic> json) => SpecialistReviewModel(
        id: json['id'] as String? ?? 'rev_default',
        authorName: json['authorName'] as String? ?? 'Verified Mother',
        rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
        comment: json['comment'] as String? ?? '',
        date: json['date'] as String? ?? '',
      );

  final String id;
  final String authorName;
  final double rating;
  final String comment;
  final String date;

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorName': authorName,
        'rating': rating,
        'comment': comment,
        'date': date,
      };

  SpecialistReview toEntity() => SpecialistReview(
        id: id,
        authorName: authorName,
        rating: rating,
        comment: comment,
        date: date,
      );
}

class SpecialistModel {
  const SpecialistModel({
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

  factory SpecialistModel.fromJson(
    Map<String, dynamic> json, {
    List<SpecialistSlotModel>? slotsOverride,
  }) {
    final name = ((json['fullName'] ?? json['name']) as String?)?.trim() ?? 'Specialist';
    final specialty = (json['specialty'] as String?) ?? 'Child Development';
    final specialties =
        (json['specialties'] as List<dynamic>?)?.cast<String>() ?? <String>[specialty];

    final rawVerification = json['verificationStatus'] as String?;
    final verificationStatus = rawVerification ??
        ((json['isVerified'] as bool? ?? false) ? 'VERIFIED' : 'PENDING');
    final isVerified = rawVerification != null
        ? rawVerification.toUpperCase() == 'VERIFIED'
        : (json['isVerified'] as bool? ?? false);

    final parsedSlots = slotsOverride ??
        (json['availableSlots'] as List<dynamic>?)
            ?.map((s) => SpecialistSlotModel.fromJson(s as Map<String, dynamic>))
            .toList() ??
        const <SpecialistSlotModel>[];

    final parsedAvailability = (json['availability'] as List<dynamic>?)
            ?.map((a) => SpecialistAvailabilityModel.fromJson(a as Map<String, dynamic>))
            .toList() ??
        const <SpecialistAvailabilityModel>[];

    final rawNextAvailable = json['nextAvailable'] as String?;

    return SpecialistModel(
      id: json['id'] as String,
      name: name,
      title: (json['title'] as String?) ??
          (specialties.length > 1 ? specialties.join(' • ') : specialty),
      specialty: specialty,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.9,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      feeEgp: ((json['consultationFee'] ?? json['feeEgp']) as num?)?.toInt() ?? 0,
      isVerified: isVerified,
      avatarInitials: (json['avatarInitials'] as String?) ?? initialsFromName(name),
      clinicLocation: (json['clinicLocation'] as String?) ?? 'Online & Clinic (Egypt)',
      nextAvailable: rawNextAvailable ?? _deriveNextAvailable(parsedSlots),
      bio: (json['bio'] as String?) ?? '',
      languages: (json['languages'] as List<dynamic>?)?.cast<String>() ??
          const ['Arabic', 'English'],
      sessionFormats: (json['sessionFormats'] as List<dynamic>?)?.cast<String>() ??
          const ['telehealth', 'in_person'],
      yearsExperience: (json['yearsExperience'] as num?)?.toInt() ?? 5,
      profileImageUrl: json['profileImageUrl'] as String?,
      specialties: specialties,
      availability: parsedAvailability,
      verificationStatus: verificationStatus,
      availableSlots: parsedSlots,
      reviews: (json['reviews'] as List<dynamic>?)
              ?.map((r) => SpecialistReviewModel.fromJson(r as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  static String initialsFromName(String fullName) {
    final parts = fullName
        .replaceFirst(RegExp(r'^Dr\.?\s*', caseSensitive: false), '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'SP';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  static String _deriveNextAvailable(List<SpecialistSlotModel> slots) {
    if (slots.isEmpty) return 'Check Availability';
    final dt = slots.first.dateTime;
    return '${dt.month}/${dt.day} • ${SpecialistSlot.formatTime12h(dt)}';
  }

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
  final List<SpecialistAvailabilityModel> availability;
  final String verificationStatus;
  final List<SpecialistSlotModel> availableSlots;
  final List<SpecialistReviewModel> reviews;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'title': title,
        'specialty': specialty,
        'rating': rating,
        'reviewCount': reviewCount,
        'feeEgp': feeEgp,
        'isVerified': isVerified,
        'avatarInitials': avatarInitials,
        'clinicLocation': clinicLocation,
        'nextAvailable': nextAvailable,
        'bio': bio,
        'languages': languages,
        'sessionFormats': sessionFormats,
        'yearsExperience': yearsExperience,
        'profileImageUrl': ?profileImageUrl,
        'specialties': specialties,
        'availability': availability.map((a) => a.toJson()).toList(),
        'verificationStatus': verificationStatus,
        'availableSlots': availableSlots.map((s) => s.toJson()).toList(),
        'reviews': reviews.map((r) => r.toJson()).toList(),
      };

  Specialist toEntity() => Specialist(
        id: id,
        name: name,
        title: title,
        specialty: specialty,
        rating: rating,
        reviewCount: reviewCount,
        feeEgp: feeEgp,
        isVerified: isVerified,
        avatarInitials: avatarInitials,
        clinicLocation: clinicLocation,
        nextAvailable: nextAvailable,
        bio: bio,
        languages: languages,
        sessionFormats: sessionFormats,
        yearsExperience: yearsExperience,
        profileImageUrl: profileImageUrl,
        specialties: specialties,
        availability: availability.map((a) => a.toEntity()).toList(),
        verificationStatus: verificationStatus,
        availableSlots: availableSlots.map((s) => s.toEntity()).toList(),
        reviews: reviews.map((r) => r.toEntity()).toList(),
      );
}
