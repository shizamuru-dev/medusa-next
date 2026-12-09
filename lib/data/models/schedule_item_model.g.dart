// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ScheduleItemModel _$ScheduleItemModelFromJson(Map<String, dynamic> json) =>
    ScheduleItemModel(
      id: json['id'] as String,
      title: json['title'] as String,
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
      location: json['location'] as String?,
      teacher: json['teacher'] as String?,
      date: DateTime.parse(json['date'] as String),
      type: json['type'] as String? ?? 'lecture',
      subgroups: (json['subgroups'] as List<dynamic>?)
          ?.map(
            (e) => ScheduleSubgroupModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );

Map<String, dynamic> _$ScheduleItemModelToJson(ScheduleItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'startTime': instance.startTime,
      'endTime': instance.endTime,
      'location': instance.location,
      'teacher': instance.teacher,
      'date': instance.date.toIso8601String(),
      'type': instance.type,
      'subgroups': instance.subgroups,
    };

ScheduleSubgroupModel _$ScheduleSubgroupModelFromJson(
  Map<String, dynamic> json,
) => ScheduleSubgroupModel(
  name: json['name'] as String,
  location: json['location'] as String?,
  teacher: json['teacher'] as String?,
);

Map<String, dynamic> _$ScheduleSubgroupModelToJson(
  ScheduleSubgroupModel instance,
) => <String, dynamic>{
  'name': instance.name,
  'location': instance.location,
  'teacher': instance.teacher,
};
