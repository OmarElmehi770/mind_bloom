import 'package:mommies_groub/core/domain/semantic_types.dart';
import 'package:mommies_groub/core/utils/age_calculator.dart';
import '../services/emergency_keyword_detector.dart';

class ArticleSnippet {
  const ArticleSnippet({
    required this.id,
    required this.title,
    required this.category,
    required this.readTimeMinutes,
    required this.snippet,
  });

  final String id;
  final String title;
  final String category;
  final int readTimeMinutes;
  final String snippet;
}

class MonitoringPlanSnippet {
  const MonitoringPlanSnippet({
    required this.planTitle,
    required this.taskTitle,
    required this.gameTitle,
    required this.scheduledDate,
  });

  final String planTitle;
  final String taskTitle;
  final String gameTitle;
  final DateTime scheduledDate;
}

class AiSourceReference {
  const AiSourceReference({
    required this.title,
    required this.organization,
    required this.url,
    this.section,
  });

  final String title;
  final String organization;
  final String url;
  final String? section;
}

class AiMonitoringTask {
  const AiMonitoringTask({
    required this.title,
    required this.description,
    this.frequency,
    this.durationDays,
  });

  final String title;
  final String description;
  final String? frequency;
  final int? durationDays;
}

class AiEmergencyInfo {
  const AiEmergencyInfo({
    required this.emergencyType,
    required this.emergencyNumber,
    required this.title,
    required this.message,
    this.firstAidSteps = const [],
  });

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
