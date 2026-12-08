import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';
import '../../../domain/entities/teacher.dart';

abstract class TeacherState extends Equatable {
  const TeacherState();

  @override
  List<Object?> get props => [];
}

class TeacherInitial extends TeacherState {
  const TeacherInitial();
}

class TeacherLoading extends TeacherState {
  const TeacherLoading();
}

class TeacherSearchLoaded extends TeacherState {
  final List<Teacher> teachers;

  const TeacherSearchLoaded(this.teachers);

  @override
  List<Object?> get props => [teachers];
}

class TeacherIdLoaded extends TeacherState {
  final int teacherId;

  const TeacherIdLoaded(this.teacherId);

  @override
  List<Object?> get props => [teacherId];
}

class TeacherError extends TeacherState {
  final Failure failure;

  const TeacherError(this.failure);

  @override
  List<Object?> get props => [failure];
}
