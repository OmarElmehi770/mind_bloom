import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/specialists_repository.dart';
import 'specialists_state.dart';

class SpecialistsCubit extends Cubit<SpecialistsState> {
  SpecialistsCubit(this._repository) : super(const SpecialistsState());

  final SpecialistsRepository _repository;

  Future<void> loadSpecialists() async {
    emit(state.copyWith(status: SpecialistsStatus.loading));

    final result = await _repository.getSpecialists(
      query: state.query,
      specialty: state.selectedSpecialty,
      format: state.selectedFormat,
      maxFee: state.maxFee,
    );

    result.when(
      success: (data) => emit(state.copyWith(
        status: SpecialistsStatus.success,
        specialists: data,
      )),
      failure: (failure) => emit(state.copyWith(
        status: SpecialistsStatus.failure,
        errorMessage: failure.message,
      )),
    );
  }

  void search(String query) {
    emit(state.copyWith(query: query));
    loadSpecialists();
  }

  void filterSpecialty(String specialty) {
    emit(state.copyWith(selectedSpecialty: specialty));
    loadSpecialists();
  }

  void filterFormat(String format) {
    emit(state.copyWith(selectedFormat: format));
    loadSpecialists();
  }

  void filterMaxFee(double? maxFee) {
    emit(state.copyWith(maxFee: maxFee, clearMaxFee: maxFee == null));
    loadSpecialists();
  }

  void resetFilters() {
    emit(const SpecialistsState());
    loadSpecialists();
  }
}
