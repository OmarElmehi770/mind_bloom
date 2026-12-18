import 'package:equatable/equatable.dart';

class ConsentAuditEntry extends Equatable {
  const ConsentAuditEntry({
    required this.id,
    required this.action,
    required this.timestamp,
    required this.details,
  });

  final String id;
  final String action; // 'GRANTED', 'REVOKED', 'SCOPE_UPDATED'
  final DateTime timestamp;
  final String details;

  @override
  List<Object?> get props => [id, action, timestamp, details];
}

class ConsentRecord extends Equatable {
  const ConsentRecord({
    required this.id,
    required this.childId,
    required this.childName,
    required this.specialistId,
    required this.specialistName,
    required this.specialistTitle,
    required this.specialistAvatarInitials,
    required this.isGranted,
    required this.scope,
    required this.grantedAt,
    this.revokedAt,
    this.auditLog = const [],
  });

  final String id;
  final String childId;
  final String childName;
  final String specialistId;
  final String specialistName;
  final String specialistTitle;
  final String specialistAvatarInitials;
  final bool isGranted;
  final List<String> scope; // 'milestones', 'diary', 'assessments'
  final DateTime grantedAt;
  final DateTime? revokedAt;
  final List<ConsentAuditEntry> auditLog;

  ConsentRecord copyWith({
    bool? isGranted,
    List<String>? scope,
    DateTime? revokedAt,
    List<ConsentAuditEntry>? auditLog,
  }) =>
      ConsentRecord(
        id: id,
        childId: childId,
        childName: childName,
        specialistId: specialistId,
        specialistName: specialistName,
        specialistTitle: specialistTitle,
        specialistAvatarInitials: specialistAvatarInitials,
        isGranted: isGranted ?? this.isGranted,
        scope: scope ?? this.scope,
        grantedAt: grantedAt,
        revokedAt: revokedAt ?? this.revokedAt,
        auditLog: auditLog ?? this.auditLog,
      );

  @override
  List<Object?> get props => [
        id,
        childId,
        childName,
        specialistId,
        specialistName,
        specialistTitle,
        specialistAvatarInitials,
        isGranted,
        scope,
        grantedAt,
        revokedAt,
        auditLog,
      ];
}
