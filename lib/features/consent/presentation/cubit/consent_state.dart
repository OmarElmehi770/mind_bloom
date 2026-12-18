import 'package:equatable/equatable.dart';
import '../../domain/entities/consent_record.dart';

enum ConsentStatus { initial, loading, success, failure }

class ConsentState extends Equatable {
  const ConsentState({
    this.status = ConsentStatus.initial,
    this.consents = const [],
    this.selectedChildId,
    this.errorMessage,
    this.actionConsentId,
  });

  final ConsentStatus status;
  final List<ConsentRecord> consents;
  final String? selectedChildId;
  final String? errorMessage;
  final String? actionConsentId;

  List<ConsentRecord> get filteredConsents {
    if (selectedChildId == null || selectedChildId == 'all') {
      return consents;
    }
    return consents.where((c) => c.childId == selectedChildId).toList();
  }

  int get activeConsentsCount =>
      consents.where((c) => c.isGranted).length;

  int get revokedConsentsCount =>
      consents.where((c) => !c.isGranted).length;

  ConsentState copyWith({
    ConsentStatus? status,
    List<ConsentRecord>? consents,
    String? selectedChildId,
    String? errorMessage,
    String? actionConsentId,
  }) =>
      ConsentState(
        status: status ?? this.status,
        consents: consents ?? this.consents,
        selectedChildId: selectedChildId ?? this.selectedChildId,
        errorMessage: errorMessage,
        actionConsentId: actionConsentId,
      );

  @override
  List<Object?> get props => [
        status,
        consents,
        selectedChildId,
        errorMessage,
        actionConsentId,
      ];
}
