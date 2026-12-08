import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../../../domain/repositories/schedule_repository.dart';
import 'schedule_event.dart';
import 'schedule_state.dart';

class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  final ScheduleRepository scheduleRepository;
  int _groupRequestId = 0;

  ScheduleBloc(this.scheduleRepository) : super(const ScheduleInitial()) {
    on<FetchGroupScheduleEvent>(_onFetchGroupSchedule);
    on<FetchCurrentGroupScheduleEvent>(_onFetchCurrentGroupSchedule);
    on<RefreshGroupScheduleEvent>(_onRefreshGroupSchedule);
    on<FetchTeacherScheduleEvent>(_onFetchTeacherSchedule);
    on<FetchAuditoriumScheduleEvent>(_onFetchAuditoriumSchedule);
  }

  Future<void> _onFetchGroupSchedule(
    FetchGroupScheduleEvent event,
    Emitter<ScheduleState> emit,
  ) async {
    final requestId = ++_groupRequestId;
    emit(const ScheduleLoading());
    try {
      final schedule = await scheduleRepository.getGroupSchedule(
        event.groupId,
        week: event.week,
      );
      if (requestId == _groupRequestId) emit(ScheduleLoaded(schedule));
    } catch (e) {
      if (requestId == _groupRequestId) {
        emit(ScheduleError(_mapExceptionToFailure(e)));
      }
    }
  }

  Future<void> _onFetchCurrentGroupSchedule(
    FetchCurrentGroupScheduleEvent event,
    Emitter<ScheduleState> emit,
  ) async {
    emit(const ScheduleLoading());
    try {
      final schedule = await scheduleRepository.getCurrentGroupSchedule(
        event.groupId,
        week: event.week,
      );
      emit(ScheduleLoaded(schedule));
    } catch (e) {
      emit(ScheduleError(_mapExceptionToFailure(e)));
    }
  }

  Future<void> _onRefreshGroupSchedule(
    RefreshGroupScheduleEvent event,
    Emitter<ScheduleState> emit,
  ) async {
    final requestId = ++_groupRequestId;
    emit(const ScheduleLoading());
    try {
      final schedule = await scheduleRepository.getGroupSchedule(
        event.groupId,
        week: event.week,
        forceRefresh: true,
      );
      if (requestId == _groupRequestId) emit(ScheduleLoaded(schedule));
    } catch (e) {
      if (requestId == _groupRequestId) {
        emit(ScheduleError(_mapExceptionToFailure(e)));
      }
    }
  }

  Future<void> _onFetchTeacherSchedule(
    FetchTeacherScheduleEvent event,
    Emitter<ScheduleState> emit,
  ) async {
    emit(const ScheduleLoading());
    try {
      final schedule = await scheduleRepository.getTeacherSchedule(
        event.teacherId,
      );
      emit(ScheduleLoaded(schedule));
    } catch (e) {
      emit(ScheduleError(_mapExceptionToFailure(e)));
    }
  }

  Future<void> _onFetchAuditoriumSchedule(
    FetchAuditoriumScheduleEvent event,
    Emitter<ScheduleState> emit,
  ) async {
    emit(const ScheduleLoading());
    try {
      final schedule = await scheduleRepository.getAuditoriumSchedule(
        event.auditoriumId,
        week: event.week,
      );
      emit(ScheduleLoaded(schedule));
    } catch (e) {
      emit(ScheduleError(_mapExceptionToFailure(e)));
    }
  }

  Failure _mapExceptionToFailure(dynamic e) {
    if (e is Failure) {
      return e;
    }
    return UnknownFailure(e.toString());
  }
}
