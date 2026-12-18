import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/consent_repository.dart';
import 'consent_state.dart';

class ConsentCubit extends Cubit<ConsentState> {
  ConsentCubit(this._repository) : super(const ConsentState());

  final ConsentRepository _repository;

  Future<void> loadConsents({String? childId}) async {
    emit(state.copyWith(
      status: ConsentStatus.loading,
      selectedChildId: childId ?? state.selectedChildId,
    ));

    final result = await _repository.getConsents(
      childId: (childId != null && childId != 'all') ? childId : null,
    );

    result.when(
      success: (data) => emit(state.copyWith(
        status: ConsentStatus.success,
        consents: data,
      )),
      failure: (failure) => emit(state.copyWith(
        status: ConsentStatus.failure,
        errorMessage: failure.message,
      )),
    );
  }

  void filterByChild(String? childId) {
    emit(state.copyWith(selectedChildId: childId));
  }

  Future<bool> revokeConsent({
    required String consentId,
    required String reason,
  }) async {
    emit(state.copyWith(actionConsentId: consentId));

    final result = await _repository.revokeConsent(
      consentId: consentId,
      reason: reason,
    );

    return result.when(
      success: (updated) {
        final updatedList = state.consents.map((c) {
          return c.id == updated.id ? updated : c;
        }).toList();

        emit(state.copyWith(
          consents: updatedList,
          actionConsentId: null,
        ));
        return true;
      },
      failure: (failure) {
        emit(state.copyWith(
          errorMessage: failure.message,
          actionConsentId: null,
        ));
        return false;
      },
    );
  }

  Future<bool> grantConsent({
    required String consentId,
    List<String>? scope,
  }) async {
    emit(state.copyWith(actionConsentId: consentId));

    final result = await _repository.grantConsent(
      consentId: consentId,
      scope: scope,
    );

    return result.when(
      success: (updated) {
        final updatedList = state.consents.map((c) {
          return c.id == updated.id ? updated : c;
        }).toList();

        emit(state.copyWith(
          consents: updatedList,
          actionConsentId: null,
        ));
        return true;
      },
      failure: (failure) {
        emit(state.copyWith(
          errorMessage: failure.message,
          actionConsentId: null,
        ));
        return false;
      },
    );
  }

  Future<bool> updateScope({
    required String consentId,
    required List<String> scope,
  }) async {
    emit(state.copyWith(actionConsentId: consentId));

    final result = await _repository.updateConsentScope(
      consentId: consentId,
      scope: scope,
    );

    return result.when(
      success: (updated) {
        final updatedList = state.consents.map((c) {
          return c.id == updated.id ? updated : c;
        }).toList();

        emit(state.copyWith(
          consents: updatedList,
          actionConsentId: null,
        ));
        return true;
      },
      failure: (failure) {
        emit(state.copyWith(
          errorMessage: failure.message,
          actionConsentId: null,
        ));
        return false;
      },
    );
  }
}
