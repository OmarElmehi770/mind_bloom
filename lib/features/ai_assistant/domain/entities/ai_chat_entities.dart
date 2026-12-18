import 'package:mommies_groub/core/utils/age_calculator.dart';
import 'package:mommies_groub/core/utils/app_types.dart';
import '../services/emergency_keyword_detector.dart';

class ArticleSnippet {
  const ArticleSnippet({
    required this.id,
    required this.title,
    required this.category,
    required this.readTimeMinutes,
    required this.snippet,
  });

  factory ArticleSnippet.fromJson(Map<String, dynamic> json) => ArticleSnippet(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        category: json['category'] as String? ?? '',
        readTimeMinutes: (json['readTimeMinutes'] as num?)?.toInt() ?? 5,
        snippet: json['snippet'] as String? ?? '',
      );

  final String id;
  final String title;
  final String category;
  final int readTimeMinutes;
  final String snippet;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'readTimeMinutes': readTimeMinutes,
        'snippet': snippet,
      };
}

class MonitoringPlanSnippet {
  const MonitoringPlanSnippet({
    required this.planTitle,
    required this.taskTitle,
    required this.gameTitle,
    required this.scheduledDate,
  });

  factory MonitoringPlanSnippet.fromJson(Map<String, dynamic> json) =>
      MonitoringPlanSnippet(
        planTitle: json['planTitle'] as String? ?? '',
        taskTitle: json['taskTitle'] as String? ?? '',
        gameTitle: json['gameTitle'] as String? ?? '',
        scheduledDate: json['scheduledDate'] != null
            ? DateTime.parse(json['scheduledDate'] as String)
            : DateTime.now(),
      );

  final String planTitle;
  final String taskTitle;
  final String gameTitle;
  final DateTime scheduledDate;

  Map<String, dynamic> toJson() => {
        'planTitle': planTitle,
        'taskTitle': taskTitle,
        'gameTitle': gameTitle,
        'scheduledDate': scheduledDate.toIso8601String(),
      };
}

class AiSourceReference {
  const AiSourceReference({
    required this.title,
    required this.organization,
    required this.url,
    this.section,
  });

  factory AiSourceReference.fromJson(Map<String, dynamic> json) =>
      AiSourceReference(
        title: json['title'] as String? ?? '',
        organization: json['organization'] as String? ?? '',
        url: json['url'] as String? ?? '',
        section: json['section'] as String?,
      );

  final String title;
  final String organization;
  final String url;
  final String? section;

  Map<String, dynamic> toJson() => {
        'title': title,
        'organization': organization,
        'url': url,
        if (section != null) 'section': section,
      };
}

class AiMonitoringTask {
  const AiMonitoringTask({
    required this.title,
    required this.description,
    this.frequency,
    this.durationDays,
  });

  factory AiMonitoringTask.fromJson(Map<String, dynamic> json) =>
      AiMonitoringTask(
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        frequency: json['frequency'] as String?,
        durationDays: (json['durationDays'] as num?)?.toInt(),
      );

  final String title;
  final String description;
  final String? frequency;
  final int? durationDays;

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        if (frequency != null) 'frequency': frequency,
        if (durationDays != null) 'durationDays': durationDays,
      };
}

class AiEmergencyInfo {
  const AiEmergencyInfo({
    required this.emergencyType,
    required this.emergencyNumber,
    required this.title,
    required this.message,
    this.firstAidSteps = const [],
  });

  factory AiEmergencyInfo.fromJson(Map<String, dynamic> json) =>
      AiEmergencyInfo(
        emergencyType: json['emergencyType'] as String? ?? 'general',
        emergencyNumber: json['emergencyNumber'] as String? ?? '123',
        title: json['title'] as String? ?? '',
        message: json['message'] as String? ?? '',
        firstAidSteps: (json['firstAidSteps'] as List<dynamic>?)
                ?.whereType<String>()
                .toList() ??
            const [],
      );

  final String emergencyType;
  final String emergencyNumber;
  final String title;
  final String message;
  final List<String> firstAidSteps;

  EmergencyScenario get scenario {
    switch (emergencyType.trim().toLowerCase()) {
      case 'choking':
        return EmergencyScenario.choking;
      case 'seizure':
        return EmergencyScenario.seizure;
      case 'breathing':
        return EmergencyScenario.breathing;
      default:
        return EmergencyScenario.general;
    }
  }

  Map<String, dynamic> toJson() => {
        'emergencyType': emergencyType,
        'emergencyNumber': emergencyNumber,
        'title': title,
        'message': message,
        'firstAidSteps': firstAidSteps,
      };
}

class SpecialistSnippet {
  const SpecialistSnippet({
    required this.id,
    required this.name,
    required this.title,
    required this.specialty,
    required this.rating,
    required this.reviewCount,
    required this.feeEgp,
    required this.clinicLocation,
    required this.nextAvailable,
    this.isVerified = true,
    this.avatarInitials = 'MD',
    this.yearsExperience,
    this.city,
    this.languages = const [],
    this.sessionFormats = const [],
  });

  factory SpecialistSnippet.fromJson(Map<String, dynamic> json) =>
      SpecialistSnippet(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        title: json['title'] as String? ?? '',
        specialty: json['specialty'] as String? ?? '',
        rating: (json['rating'] as num?)?.toDouble() ?? 4.9,
        reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
        feeEgp: (json['feeEgp'] as num?)?.toInt() ?? 0,
        clinicLocation: json['clinicLocation'] as String? ?? '',
        nextAvailable: json['nextAvailable'] as String? ?? '',
        isVerified: json['isVerified'] as bool? ?? true,
        avatarInitials: json['avatarInitials'] as String? ?? 'MD',
        yearsExperience: (json['yearsExperience'] as num?)?.toInt(),
        city: json['city'] as String?,
        languages: (json['languages'] as List<dynamic>?)
                ?.whereType<String>()
                .toList() ??
            const [],
        sessionFormats: (json['sessionFormats'] as List<dynamic>?)
                ?.whereType<String>()
                .toList() ??
            const [],
      );

  final String id;
  final String name;
  final String title;
  final String specialty;
  final double rating;
  final int reviewCount;
  final int feeEgp;
  final String clinicLocation;
  final String nextAvailable;
  final bool isVerified;
  final String avatarInitials;
  final int? yearsExperience;
  final String? city;
  final List<String> languages;
  final List<String> sessionFormats;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'title': title,
        'specialty': specialty,
        'rating': rating,
        'reviewCount': reviewCount,
        'feeEgp': feeEgp,
        'clinicLocation': clinicLocation,
        'nextAvailable': nextAvailable,
        'isVerified': isVerified,
        'avatarInitials': avatarInitials,
        if (yearsExperience != null) 'yearsExperience': yearsExperience,
        if (city != null) 'city': city,
        'languages': languages,
        'sessionFormats': sessionFormats,
      };
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.triageLevel,
    this.suggestedArticle,
    this.monitoringPlan,
    this.specialists = const [],
    this.clarifyingQuestions,
    this.isEmergency = false,
    this.isOutOfScope = false,
    this.conversationId,
    this.detectedLanguage,
    this.sources = const [],
    this.safetyStatus,
    this.triageReason,
    this.showTriageBanner = true,
    this.monitoringTasks = const [],
    this.followUpQuestions = const [],
    this.newObservations = const [],
    this.emergencyInfo,
    this.disclaimer,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final triageStr = json['triageLevel'] as String?;
    final triageLevel = triageStr == null
        ? null
        : TriageLevel.values.cast<TriageLevel?>().firstWhere(
              (t) => t?.name == triageStr,
              orElse: () => null,
            );

    return ChatMessage(
      id: json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      isUser: json['isUser'] as bool? ?? false,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      triageLevel: triageLevel,
      suggestedArticle: json['suggestedArticle'] is Map
          ? ArticleSnippet.fromJson(
              Map<String, dynamic>.from(json['suggestedArticle'] as Map),
            )
          : null,
      monitoringPlan: json['monitoringPlan'] is Map
          ? MonitoringPlanSnippet.fromJson(
              Map<String, dynamic>.from(json['monitoringPlan'] as Map),
            )
          : null,
      specialists: (json['specialists'] as List<dynamic>?)
              ?.whereType<Map>()
              .map((m) => SpecialistSnippet.fromJson(Map<String, dynamic>.from(m)))
              .toList() ??
          const [],
      clarifyingQuestions: (json['clarifyingQuestions'] as List<dynamic>?)
          ?.whereType<String>()
          .toList(),
      isEmergency: json['isEmergency'] as bool? ?? false,
      isOutOfScope: json['isOutOfScope'] as bool? ?? false,
      conversationId: json['conversationId'] as String?,
      detectedLanguage: json['detectedLanguage'] as String?,
      sources: (json['sources'] as List<dynamic>?)
              ?.whereType<Map>()
              .map((m) => AiSourceReference.fromJson(Map<String, dynamic>.from(m)))
              .toList() ??
          const [],
      safetyStatus: json['safetyStatus'] as String?,
      triageReason: json['triageReason'] as String?,
      showTriageBanner: json['showTriageBanner'] as bool? ?? true,
      monitoringTasks: (json['monitoringTasks'] as List<dynamic>?)
              ?.whereType<Map>()
              .map((m) => AiMonitoringTask.fromJson(Map<String, dynamic>.from(m)))
              .toList() ??
          const [],
      followUpQuestions: (json['followUpQuestions'] as List<dynamic>?)
              ?.whereType<String>()
              .toList() ??
          const [],
      newObservations: (json['newObservations'] as List<dynamic>?)
              ?.whereType<String>()
              .toList() ??
          const [],
      emergencyInfo: json['emergencyInfo'] is Map
          ? AiEmergencyInfo.fromJson(
              Map<String, dynamic>.from(json['emergencyInfo'] as Map),
            )
          : null,
      disclaimer: json['disclaimer'] as String?,
    );
  }

  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final TriageLevel? triageLevel;
  final ArticleSnippet? suggestedArticle;
  final MonitoringPlanSnippet? monitoringPlan;
  final List<SpecialistSnippet> specialists;
  final List<String>? clarifyingQuestions;
  final bool isEmergency;
  final bool isOutOfScope;
  final String? conversationId;
  final String? detectedLanguage;
  final List<AiSourceReference> sources;
  final String? safetyStatus;
  final String? triageReason;
  final bool showTriageBanner;
  final List<AiMonitoringTask> monitoringTasks;
  final List<String> followUpQuestions;
  final List<String> newObservations;
  final AiEmergencyInfo? emergencyInfo;
  final String? disclaimer;

  bool get isRtl => detectedLanguage?.toLowerCase() == 'ar';

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isUser': isUser,
        'timestamp': timestamp.toIso8601String(),
        if (triageLevel != null) 'triageLevel': triageLevel!.name,
        if (suggestedArticle != null)
          'suggestedArticle': suggestedArticle!.toJson(),
        if (monitoringPlan != null) 'monitoringPlan': monitoringPlan!.toJson(),
        if (specialists.isNotEmpty)
          'specialists': specialists.map((s) => s.toJson()).toList(),
        if (clarifyingQuestions != null)
          'clarifyingQuestions': clarifyingQuestions,
        'isEmergency': isEmergency,
        'isOutOfScope': isOutOfScope,
        if (conversationId != null) 'conversationId': conversationId,
        if (detectedLanguage != null) 'detectedLanguage': detectedLanguage,
        if (sources.isNotEmpty)
          'sources': sources.map((s) => s.toJson()).toList(),
        if (safetyStatus != null) 'safetyStatus': safetyStatus,
        if (triageReason != null) 'triageReason': triageReason,
        'showTriageBanner': showTriageBanner,
        if (monitoringTasks.isNotEmpty)
          'monitoringTasks': monitoringTasks.map((t) => t.toJson()).toList(),
        if (followUpQuestions.isNotEmpty) 'followUpQuestions': followUpQuestions,
        if (newObservations.isNotEmpty) 'newObservations': newObservations,
        if (emergencyInfo != null) 'emergencyInfo': emergencyInfo!.toJson(),
        if (disclaimer != null) 'disclaimer': disclaimer,
      };

  ChatMessage copyWith({
    String? id,
    String? text,
    bool? isUser,
    DateTime? timestamp,
    TriageLevel? triageLevel,
    ArticleSnippet? suggestedArticle,
    MonitoringPlanSnippet? monitoringPlan,
    List<SpecialistSnippet>? specialists,
    List<String>? clarifyingQuestions,
    bool? isEmergency,
    bool? isOutOfScope,
    String? conversationId,
    String? detectedLanguage,
    List<AiSourceReference>? sources,
    String? safetyStatus,
    String? triageReason,
    bool? showTriageBanner,
    List<AiMonitoringTask>? monitoringTasks,
    List<String>? followUpQuestions,
    List<String>? newObservations,
    AiEmergencyInfo? emergencyInfo,
    String? disclaimer,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      triageLevel: triageLevel ?? this.triageLevel,
      suggestedArticle: suggestedArticle ?? this.suggestedArticle,
      monitoringPlan: monitoringPlan ?? this.monitoringPlan,
      specialists: specialists ?? this.specialists,
      clarifyingQuestions: clarifyingQuestions ?? this.clarifyingQuestions,
      isEmergency: isEmergency ?? this.isEmergency,
      isOutOfScope: isOutOfScope ?? this.isOutOfScope,
      conversationId: conversationId ?? this.conversationId,
      detectedLanguage: detectedLanguage ?? this.detectedLanguage,
      sources: sources ?? this.sources,
      safetyStatus: safetyStatus ?? this.safetyStatus,
      triageReason: triageReason ?? this.triageReason,
      showTriageBanner: showTriageBanner ?? this.showTriageBanner,
      monitoringTasks: monitoringTasks ?? this.monitoringTasks,
      followUpQuestions: followUpQuestions ?? this.followUpQuestions,
      newObservations: newObservations ?? this.newObservations,
      emergencyInfo: emergencyInfo ?? this.emergencyInfo,
      disclaimer: disclaimer ?? this.disclaimer,
    );
  }
}

class ChildContext {
  const ChildContext({
    required this.childId,
    required this.childName,
    required this.ageBand,
    required this.milestonesAchievedCount,
    required this.observationsCount,
    this.ageMonths,
    this.gender,
    this.milestonesAchieved = const [],
    this.milestonesNotYet = const [],
    this.observations = const [],
    this.assessmentResults = const [],
  });

  final String childId;
  final String childName;
  final AgeBand ageBand;
  final int milestonesAchievedCount;
  final int observationsCount;
  final int? ageMonths;
  final String? gender;
  final List<String> milestonesAchieved;
  final List<String> milestonesNotYet;
  final List<String> observations;
  final List<String> assessmentResults;

  ChildContext copyWith({
    String? childId,
    String? childName,
    AgeBand? ageBand,
    int? milestonesAchievedCount,
    int? observationsCount,
    int? ageMonths,
    String? gender,
    List<String>? milestonesAchieved,
    List<String>? milestonesNotYet,
    List<String>? observations,
    List<String>? assessmentResults,
  }) {
    return ChildContext(
      childId: childId ?? this.childId,
      childName: childName ?? this.childName,
      ageBand: ageBand ?? this.ageBand,
      milestonesAchievedCount:
          milestonesAchievedCount ?? this.milestonesAchievedCount,
      observationsCount: observationsCount ?? this.observationsCount,
      ageMonths: ageMonths ?? this.ageMonths,
      gender: gender ?? this.gender,
      milestonesAchieved: milestonesAchieved ?? this.milestonesAchieved,
      milestonesNotYet: milestonesNotYet ?? this.milestonesNotYet,
      observations: observations ?? this.observations,
      assessmentResults: assessmentResults ?? this.assessmentResults,
    );
  }
}
