import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/entities/child.dart';

class AddChildState extends Equatable {
  const AddChildState({
    this.dateOfBirth,
    this.sex,
    this.photoBytes,
    this.status = SubmitStatus.idle,
    this.createdChild,
    this.errorMessage,
  });

  final DateTime? dateOfBirth;
  final BiologicalSex? sex;
  final Uint8List? photoBytes;
  final SubmitStatus status;
  final Child? createdChild;
  final String? errorMessage;

  AddChildState copyWith({
    DateTime? dateOfBirth,
    BiologicalSex? sex,
    Uint8List? photoBytes,
    bool clearPhoto = false,
    SubmitStatus? status,
    Child? createdChild,
    String? errorMessage,
  }) =>
      AddChildState(
        dateOfBirth: dateOfBirth ?? this.dateOfBirth,
        sex: sex ?? this.sex,
        photoBytes: clearPhoto ? null : (photoBytes ?? this.photoBytes),
        status: status ?? this.status,
        createdChild: createdChild ?? this.createdChild,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [dateOfBirth, sex, photoBytes, status, createdChild, errorMessage];
}
