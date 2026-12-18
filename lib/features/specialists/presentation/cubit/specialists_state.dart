import 'package:equatable/equatable.dart';
import '../../domain/entities/specialist.dart';

enum SpecialistsStatus { initial, loading, success, failure }

class SpecialistsState extends Equatable {
  const SpecialistsState({
    this.status = SpecialistsStatus.initial,
    this.specialists = const [],
    this.query = '',
    this.selectedSpecialty = 'All',
    this.selectedFormat = 'all',
    this.maxFee,
    this.errorMessage,
  });

  final SpecialistsStatus status;
  final List<Specialist> specialists;
  final String query;
  final String selectedSpecialty;
  final String selectedFormat; // 'all' | 'telehealth' | 'in_person'
  final double? maxFee;
  final String? errorMessage;

  SpecialistsState copyWith({
    SpecialistsStatus? status,
    List<Specialist>? specialists,
    String? query,
    String? selectedSpecialty,
    String? selectedFormat,
    double? maxFee,
    bool clearMaxFee = false,
    String? errorMessage,
  }) =>
      SpecialistsState(
        status: status ?? this.status,
        specialists: specialists ?? this.specialists,
        query: query ?? this.query,
        selectedSpecialty: selectedSpecialty ?? this.selectedSpecialty,
        selectedFormat: selectedFormat ?? this.selectedFormat,
        maxFee: clearMaxFee ? null : (maxFee ?? this.maxFee),
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        specialists,
        query,
        selectedSpecialty,
        selectedFormat,
        maxFee,
        errorMessage,
      ];
}
