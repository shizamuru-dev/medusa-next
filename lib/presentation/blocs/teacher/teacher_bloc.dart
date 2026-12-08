import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../../../domain/repositories/teacher_repository.dart';
import 'teacher_event.dart';
import 'teacher_state.dart';

class TeacherBloc extends Bloc<TeacherEvent, TeacherState> {
  final TeacherRepository teacherRepository;

  TeacherBloc(this.teacherRepository) : super(const TeacherInitial()) {
    on<SearchTeachersEvent>(_onSearchTeachers);
    on<GetTeacherIdEvent>(_onGetTeacherId);
  }

  Future<void> _onSearchTeachers(
    SearchTeachersEvent event,
    Emitter<TeacherState> emit,
  ) async {
    emit(const TeacherLoading());
    try {
      final teachers = await teacherRepository.searchTeachers(event.query);
      emit(TeacherSearchLoaded(teachers));
    } catch (e) {
      emit(TeacherError(_mapExceptionToFailure(e)));
    }
  }

  Future<void> _onGetTeacherId(
    GetTeacherIdEvent event,
    Emitter<TeacherState> emit,
  ) async {
    emit(const TeacherLoading());
    try {
      final teacherId = await teacherRepository.getTeacherId(event.name);
      emit(TeacherIdLoaded(teacherId));
    } catch (e) {
      emit(TeacherError(_mapExceptionToFailure(e)));
    }
  }

  Failure _mapExceptionToFailure(dynamic e) {
    if (e is Failure) {
      return e;
    }
    return UnknownFailure(e.toString());
  }
}
