import 'package:equatable/equatable.dart';

class ScheduleItem extends Equatable {
  final String id;
  final String title;
  final String startTime;
  final String endTime;
  final String? location;
  final String? teacher;
  final DateTime date;
  final ScheduleItemType type;
  final List<ScheduleSubgroup>? subgroups;

  const ScheduleItem({
    required this.id,
    required this.title,
    required this.startTime,
    required this.endTime,
    this.location,
    this.teacher,
    required this.date,
    this.type = ScheduleItemType.lecture,
    this.subgroups,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    startTime,
    endTime,
    location,
    teacher,
    date,
    type,
    subgroups,
  ];
}

class ScheduleSubgroup extends Equatable {
  final String name;
  final String? subject;
  final String? location;
  final String? teacher;
  final String? type;

  const ScheduleSubgroup({
    required this.name,
    this.subject,
    this.location,
    this.teacher,
    this.type,
  });

  @override
  List<Object?> get props => [name, subject, location, teacher, type];
}

enum ScheduleItemType { lecture, practice, lab, seminar }

extension ScheduleItemTypeExtension on ScheduleItemType {
  String get displayName {
    switch (this) {
      case ScheduleItemType.lecture:
        return 'Лекция';
      case ScheduleItemType.practice:
        return 'Практика';
      case ScheduleItemType.lab:
        return 'Лабораторная';
      case ScheduleItemType.seminar:
        return 'Семинар';
    }
  }
}
