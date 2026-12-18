import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../domain/entities/child.dart';

sealed class AddChildEvent extends Equatable {
  const AddChildEvent();

  @override
  List<Object?> get props => [];
}

final class AddChildDobChanged extends AddChildEvent {
  const AddChildDobChanged(this.dateOfBirth);

  final DateTime dateOfBirth;

  @override
  List<Object?> get props => [dateOfBirth];
}

final class AddChildSexChanged extends AddChildEvent {
  const AddChildSexChanged(this.sex);

  final BiologicalSex sex;

  @override
  List<Object?> get props => [sex];
}

final class AddChildPhotoChanged extends AddChildEvent {
  const AddChildPhotoChanged(this.photoBytes);

  final Uint8List? photoBytes;

  @override
  List<Object?> get props => [photoBytes];
}

final class AddChildSubmitted extends AddChildEvent {
  const AddChildSubmitted({required this.parentId, required this.name});

  final String parentId;
  final String name;

  @override
  List<Object?> get props => [parentId, name];
}
