import '../../../specialists/data/models/specialist_model.dart';
import '../../domain/entities/consent_record.dart';

class ConsentAuditEntryModel {
  const ConsentAuditEntryModel({
    required this.id,
    required this.action,
    required this.timestamp,
    required this.details,
  });

  factory ConsentAuditEntryModel.fromJson(Map<String, dynamic> json) =>
      ConsentAuditEntryModel(
        id: json['id'] as String,
        action: json['action'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        details: json['details'] as String,
      );

  final String id;
  final String action;
  final DateTime timestamp;
  final String details;

  Map<String, dynamic> toJson() => {
        'id': id,
        'action': action,
        'timestamp': timestamp.toIso8601String(),
        'details': details,
      };

  ConsentAuditEntry toEntity() => ConsentAuditEntry(
        id: id,
        action: action,
        timestamp: timestamp,
        details: details,
      );
}

class ConsentModel {
  const ConsentModel({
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

  factory ConsentModel.fromJson(
    Map<String, dynamic> json, {
    String? childNameOverride,
    List<String>? scopeOverride,
    List<ConsentAuditEntryModel>? auditOverride,
  }) {
    final id = json['id'] as String;
    final specialistMap = json['specialist'] is Map<String, dynamic>
        ? json['specialist'] as Map<String, dynamic>
        : null;

    final specialistName = (json['specialistName'] as String?) ??
        (specialistMap?['fullName'] as String?) ??
        'Specialist';
    final specialistTitle = (json['specialistTitle'] as String?) ??
        (specialistMap?['specialty'] as String?) ??
        '';
    final specialistAvatarInitials =
        (json['specialistAvatarInitials'] as String?) ??
            SpecialistModel.initialsFromName(specialistName);

    final isGranted =
        (json['isActive'] as bool?) ?? (json['isGranted'] as bool?) ?? false;
    final grantedAt = DateTime.parse(
      ((json['grantedAt'] ?? json['createdAt']) as String),
    );
    final revokedAt = json['revokedAt'] != null
        ? DateTime.parse(json['revokedAt'] as String)
        : null;

    List<ConsentAuditEntryModel> resolveAuditLog() {
      if (auditOverride != null) return auditOverride;
      if (json['auditLog'] is List<dynamic>) {
        return (json['auditLog'] as List<dynamic>)
            .map((e) =>
                ConsentAuditEntryModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      final entries = <ConsentAuditEntryModel>[
        ConsentAuditEntryModel(
          id: 'aud_${id}_granted',
          action: 'GRANTED',
          timestamp: grantedAt,
          details: 'Clinical record access authorized for $specialistName.',
        ),
      ];
      if (revokedAt != null) {
        entries.add(ConsentAuditEntryModel(
          id: 'aud_${id}_revoked',
          action: 'REVOKED',
          timestamp: revokedAt,
          details: 'Clinical record access revoked by mother.',
        ));
      }
      return entries;
    }

    return ConsentModel(
      id: id,
      childId: json['childId'] as String,
      childName: childNameOverride ?? (json['childName'] as String?) ?? 'Child',
      specialistId: json['specialistId'] as String,
      specialistName: specialistName,
      specialistTitle: specialistTitle,
      specialistAvatarInitials: specialistAvatarInitials,
      isGranted: isGranted,
      scope: scopeOverride ??
          (json['scope'] as List<dynamic>?)?.cast<String>() ??
          const ['milestones', 'diary', 'assessments'],
      grantedAt: grantedAt,
      revokedAt: revokedAt,
      auditLog: resolveAuditLog(),
    );
  }

  final String id;
  final String childId;
  final String childName;
  final String specialistId;
  final String specialistName;
  final String specialistTitle;
  final String specialistAvatarInitials;
  final bool isGranted;
  final List<String> scope;
  final DateTime grantedAt;
  final DateTime? revokedAt;
  final List<ConsentAuditEntryModel> auditLog;

  ConsentModel copyWith({
    bool? isGranted,
    List<String>? scope,
    DateTime? grantedAt,
    DateTime? revokedAt,
    bool clearRevokedAt = false,
    List<ConsentAuditEntryModel>? auditLog,
  }) =>
      ConsentModel(
        id: id,
        childId: childId,
        childName: childName,
        specialistId: specialistId,
        specialistName: specialistName,
        specialistTitle: specialistTitle,
        specialistAvatarInitials: specialistAvatarInitials,
        isGranted: isGranted ?? this.isGranted,
        scope: scope ?? this.scope,
        grantedAt: grantedAt ?? this.grantedAt,
        revokedAt: clearRevokedAt ? null : (revokedAt ?? this.revokedAt),
        auditLog: auditLog ?? this.auditLog,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'childId': childId,
        'childName': childName,
        'specialistId': specialistId,
        'specialistName': specialistName,
        'specialistTitle': specialistTitle,
        'specialistAvatarInitials': specialistAvatarInitials,
        'isGranted': isGranted,
        'scope': scope,
        'grantedAt': grantedAt.toIso8601String(),
        if (revokedAt != null) 'revokedAt': revokedAt!.toIso8601String(),
        'auditLog': auditLog.map((e) => e.toJson()).toList(),
      };

  ConsentRecord toEntity() => ConsentRecord(
        id: id,
        childId: childId,
        childName: childName,
        specialistId: specialistId,
        specialistName: specialistName,
        specialistTitle: specialistTitle,
        specialistAvatarInitials: specialistAvatarInitials,
        isGranted: isGranted,
        scope: scope,
        grantedAt: grantedAt,
        revokedAt: revokedAt,
        auditLog: auditLog.map((e) => e.toEntity()).toList(),
      );
}
