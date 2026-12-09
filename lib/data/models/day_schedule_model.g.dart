// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'day_schedule_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DayScheduleModel _$DayScheduleModelFromJson(Map<String, dynamic> json) =>
    DayScheduleModel(
      day: json['day'] as String,
      date: json['date'] as String,
      classes: (json['classes'] as List<dynamic>)
          .map((e) => ClassModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$DayScheduleModelToJson(DayScheduleModel instance) =>
    <String, dynamic>{
      'day': instance.day,
      'date': instance.date,
      'classes': instance.classes,
    };

ClassModel _$ClassModelFromJson(Map<String, dynamic> json) => ClassModel(
  subject: json['subject'] as String,
  startTime: json['start_time'] as String,
  endTime: json['end_time'] as String,
  type: json['type'] as String?,
  subgroups: (json['subgroups'] as List<dynamic>?)
      ?.map((e) => SubgroupDetailModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ClassModelToJson(ClassModel instance) =>
    <String, dynamic>{
      'subject': instance.subject,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'type': instance.type,
      'subgroups': instance.subgroups,
    };

SubgroupDetailModel _$SubgroupDetailModelFromJson(Map<String, dynamic> json) =>
    SubgroupDetailModel(
      name: json['name'] as String,
      room: json['room'] as String?,
      instructor: json['instructor'] as String?,
    );

Map<String, dynamic> _$SubgroupDetailModelToJson(
  SubgroupDetailModel instance,
) => <String, dynamic>{
  'name': instance.name,
  'room': instance.room,
  'instructor': instance.instructor,
};
