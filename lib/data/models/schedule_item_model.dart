import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/schedule_item.dart';

part 'schedule_item_model.g.dart';

@JsonSerializable()
class ScheduleItemModel {
  final String id;
  final String title;
  final String startTime;
  final String endTime;
  final String? location;
  final String? teacher;
  final DateTime date;
  final String type;
  @JsonKey(name: 'subgroups')
  final List<ScheduleSubgroupModel>? subgroups;

  ScheduleItemModel({
    required this.id,
    required this.title,
    required this.startTime,
    required this.endTime,
    this.location,
    this.teacher,
    required this.date,
    this.type = 'lecture',
    this.subgroups,
  });

  factory ScheduleItemModel.fromJson(Map<String, dynamic> json) =>
      _$ScheduleItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$ScheduleItemModelToJson(this);

  ScheduleItem toEntity() {
    final typeMap = {
      'lecture': ScheduleItemType.lecture,
      'practice': ScheduleItemType.practice,
      'lab': ScheduleItemType.lab,
      'seminar': ScheduleItemType.seminar,
    };

    return ScheduleItem(
      id: id,
      title: title,
      startTime: startTime,
      endTime: endTime,
      location: location,
      teacher: teacher,
      date: date,
      type: typeMap[type] ?? ScheduleItemType.lecture,
      subgroups: subgroups?.map((s) => s.toEntity()).toList(),
    );
  }
}

@JsonSerializable()
class ScheduleSubgroupModel {
  final String name;
  final String? location;
  final String? teacher;

  ScheduleSubgroupModel({required this.name, this.location, this.teacher});

  factory ScheduleSubgroupModel.fromJson(Map<String, dynamic> json) =>
      _$ScheduleSubgroupModelFromJson(json);

  Map<String, dynamic> toJson() => _$ScheduleSubgroupModelToJson(this);

  ScheduleSubgroup toEntity() =>
      ScheduleSubgroup(name: name, location: location, teacher: teacher);
}
