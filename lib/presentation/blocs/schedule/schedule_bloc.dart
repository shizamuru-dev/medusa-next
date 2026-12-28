import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../../../domain/repositories/schedule_repository.dart';
import '../../utils/schedule_response.dart';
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
      await _findGroupSchedule(
        event.groupId,
        event.week,
        requestId,
        emit,
        searchBackwards: event.searchBackwards,
      );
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
      await _findGroupSchedule(
        event.groupId,
        event.week,
        requestId,
        emit,
        forceRefresh: true,
        searchBackwards: event.searchBackwards,
      );
    } catch (e) {
      if (requestId == _groupRequestId) {
        emit(ScheduleError(_mapExceptionToFailure(e)));
      }
    }
  }

  Future<void> _findGroupSchedule(
    int groupId,
    String? week,
    int requestId,
    Emitter<ScheduleState> emit, {
    bool forceRefresh = false,
    bool searchBackwards = false,
  }) async {
    DateTime? start;
    if (week != null && RegExp(r'^\d{16}$').hasMatch(week)) {
      start = DateTime(
        int.parse(week.substring(4, 8)),
        int.parse(week.substring(2, 4)),
        int.parse(week.substring(0, 2)),
      );
    }
    for (var attempt = 0; attempt < 104; attempt++) {
      String format(DateTime date) =>
          '${date.day.toString().padLeft(2, '0')}${date.month.toString().padLeft(2, '0')}${date.year.toString().padLeft(4, '0')}';
      final parameter = start == null
          ? week
          : '${format(start)}${format(start.add(const Duration(days: 6)))}';
      final schedule = await scheduleRepository.getGroupSchedule(
        groupId,
        week: parameter,
        forceRefresh: forceRefresh,
      );
      if (requestId != _groupRequestId || emit.isDone) return;
      final days = scheduleDaysFromResponse(schedule.schedule);
      final hasClasses = days.values
          .expand(classEntries)
          .any(
            (item) =>
                (item['name'] ?? item['subject'] ?? '').toString().isNotEmpty,
          );
      if (hasClasses || start == null) {
        emit(ScheduleLoaded(schedule, weekStart: start));
        return;
      }
      start = start.add(Duration(days: searchBackwards ? -7 : 7));
    }
    throw UnknownFailure('Не удалось найти занятия в течение двух лет');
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
