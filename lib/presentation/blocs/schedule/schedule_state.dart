import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';
import '../../../domain/entities/schedule.dart';

abstract class ScheduleState extends Equatable {
  const ScheduleState();

  @override
  List<Object?> get props => [];
}

class ScheduleInitial extends ScheduleState {
  const ScheduleInitial();
}

class ScheduleLoading extends ScheduleState {
  const ScheduleLoading();
}

class ScheduleLoaded extends ScheduleState {
  final Schedule schedule;

  const ScheduleLoaded(this.schedule);

  @override
  List<Object?> get props => [schedule];
}

class ScheduleError extends ScheduleState {
  final Failure failure;

  const ScheduleError(this.failure);

  @override
  List<Object?> get props => [failure];
}
