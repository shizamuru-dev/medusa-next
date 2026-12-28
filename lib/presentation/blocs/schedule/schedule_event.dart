import 'package:equatable/equatable.dart';

abstract class ScheduleEvent extends Equatable {
  const ScheduleEvent();

  @override
  List<Object?> get props => [];
}

class FetchGroupScheduleEvent extends ScheduleEvent {
  final int groupId;
  final String? week;
  final bool searchBackwards;

  const FetchGroupScheduleEvent(
    this.groupId, {
    this.week,
    this.searchBackwards = false,
  });

  @override
  List<Object?> get props => [groupId, week, searchBackwards];
}

class FetchCurrentGroupScheduleEvent extends ScheduleEvent {
  final int groupId;
  final String? week;

  const FetchCurrentGroupScheduleEvent(this.groupId, {this.week});

  @override
  List<Object?> get props => [groupId, week];
}

class RefreshGroupScheduleEvent extends ScheduleEvent {
  final int groupId;
  final String? week;
  final String? authorization;
  final bool searchBackwards;

  const RefreshGroupScheduleEvent(
    this.groupId, {
    this.week,
    this.authorization,
    this.searchBackwards = false,
  });

  @override
  List<Object?> get props => [groupId, week, authorization, searchBackwards];
}

class FetchTeacherScheduleEvent extends ScheduleEvent {
  final int teacherId;

  const FetchTeacherScheduleEvent(this.teacherId);

  @override
  List<Object?> get props => [teacherId];
}

class FetchAuditoriumScheduleEvent extends ScheduleEvent {
  final String auditoriumId;
  final String? week;

  const FetchAuditoriumScheduleEvent(this.auditoriumId, {this.week});

  @override
  List<Object?> get props => [auditoriumId, week];
}
