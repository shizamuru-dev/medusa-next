import 'package:json_annotation/json_annotation.dart';

import '../../core/utils/logger.dart';
import '../../domain/entities/schedule.dart';
import 'day_schedule_model.dart';

part 'schedule_model.g.dart';

@JsonSerializable()
class ScheduleModel {
  @JsonKey(name: 'schedule')
  final Map<String, dynamic> schedule;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool isCached;

  ScheduleModel({required this.schedule, this.isCached = false});

  factory ScheduleModel.fromJson(Map<String, dynamic> json) =>
      _$ScheduleModelFromJson(json);

  Map<String, dynamic> toJson() => _$ScheduleModelToJson(this);

  /// Parse the raw schedule data into day schedule models
  List<DayScheduleModel> parseDaySchedules() {
    final scheduleData = schedule;
    final daysList = <DayScheduleModel>[];

    // The API returns schedule as: { "monday": [...], "tuesday": [...], etc }
    scheduleData.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        // Check if this looks like a day's data
        if (value.containsKey('date') && value.containsKey('classes')) {
          try {
            final daySchedule = DayScheduleModel.fromJson(value);
            daysList.add(daySchedule);
          } catch (e) {
            AppLogger.error(
              'Error parsing day schedule for $key',
              tag: 'ScheduleModel',
              error: e,
            );
          }
        }
      }
    });

    return daysList;
  }

  Schedule toEntity() => Schedule(schedule: schedule);

  ScheduleModel copyWith({Map<String, dynamic>? schedule, bool? isCached}) {
    return ScheduleModel(
      schedule: schedule ?? this.schedule,
      isCached: isCached ?? this.isCached,
    );
  }
}
