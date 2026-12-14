import 'package:json_annotation/json_annotation.dart';

part 'day_schedule_model.g.dart';

@JsonSerializable()
class DayScheduleModel {
  @JsonKey(name: 'day')
  final String day;

  @JsonKey(name: 'date')
  final String date;

  @JsonKey(name: 'classes')
  final List<ClassModel> classes;

  DayScheduleModel({
    required this.day,
    required this.date,
    required this.classes,
  });

  factory DayScheduleModel.fromJson(Map<String, dynamic> json) =>
      _$DayScheduleModelFromJson(json);

  Map<String, dynamic> toJson() => _$DayScheduleModelToJson(this);
}

@JsonSerializable()
class ClassModel {
  @JsonKey(name: 'subject')
  final String subject;

  @JsonKey(name: 'start_time')
  final String startTime;

  @JsonKey(name: 'end_time')
  final String endTime;

  @JsonKey(name: 'type')
  final String? type;

  @JsonKey(name: 'subgroups')
  final List<SubgroupDetailModel>? subgroups;

  ClassModel({
    required this.subject,
    required this.startTime,
    required this.endTime,
    this.type,
    this.subgroups,
  });

  factory ClassModel.fromJson(Map<String, dynamic> json) =>
      _$ClassModelFromJson(json);

  Map<String, dynamic> toJson() => _$ClassModelToJson(this);

  /// Check if this class has multiple subgroups
  bool hasMultipleSubgroups() {
    return subgroups != null && subgroups!.length > 1;
  }

  /// Check if this class has any subgroups
  bool hasSubgroups() {
    return subgroups != null && subgroups!.isNotEmpty;
  }
}

@JsonSerializable()
class SubgroupDetailModel {
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? type;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? subject;
  @JsonKey(name: 'name')
  final String name;

  @JsonKey(name: 'room')
  final String? room;

  @JsonKey(name: 'instructor')
  final String? instructor;

  SubgroupDetailModel({
    required this.name,
    this.type,
    this.subject,
    this.room,
    this.instructor,
  });

  factory SubgroupDetailModel.fromJson(Map<String, dynamic> json) =>
      _$SubgroupDetailModelFromJson(json);

  Map<String, dynamic> toJson() => _$SubgroupDetailModelToJson(this);
}
