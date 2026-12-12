import 'package:flutter/material.dart';

import '../../data/models/day_schedule_model.dart';
import '../../domain/entities/schedule_item.dart';
import '../widgets/schedule_item_widget.dart';

class ScheduleBuilder {
  /// Combine explicitly identified subgroups only when their full time slot matches.
  static List<ClassModel> groupSubgroups(List<ClassModel> classes) {
    final result = <ClassModel>[];
    for (final lesson in classes) {
      final groups = lesson.subgroups;
      final canGroup =
          lesson.startTime.trim().isNotEmpty &&
          lesson.endTime.trim().isNotEmpty &&
          groups != null &&
          groups.isNotEmpty &&
          groups.every((group) => group.name.trim().isNotEmpty);
      final index = canGroup
          ? result.indexWhere(
              (existing) =>
                  existing.startTime.trim() == lesson.startTime.trim() &&
                  existing.endTime.trim() == lesson.endTime.trim() &&
                  existing.subgroups != null &&
                  existing.subgroups!.isNotEmpty &&
                  existing.subgroups!.every(
                    (group) => group.name.trim().isNotEmpty,
                  ) &&
                  !existing.subgroups!.any(
                    (group) => groups.any((other) => other.name == group.name),
                  ),
            )
          : -1;
      if (index < 0) {
        result.add(lesson);
        continue;
      }
      final previous = result[index];
      result[index] = ClassModel(
        subject: previous.subject == lesson.subject
            ? previous.subject
            : 'По подгруппам',
        startTime: previous.startTime,
        endTime: previous.endTime,
        type: previous.type,
        subgroups: [...previous.subgroups!, ...groups!],
      );
    }
    return result;
  }

  /// Convert ClassModel to ScheduleItemWidget
  static ScheduleItemWidget buildScheduleItem(
    ClassModel classModel, {
    required Color borderColor,
    required DateTime date,
  }) {
    final subgroups = classModel.subgroups
        ?.map(
          (sg) => ScheduleSubgroup(
            name: sg.name,
            subject: sg.subject,
            location: sg.room,
            teacher: sg.instructor,
          ),
        )
        .toList();

    return ScheduleItemWidget(
      title: classModel.subject,
      time: '${classModel.startTime} - ${classModel.endTime}',
      location: subgroups?.firstOrNull?.name.isEmpty == true
          ? subgroups?.firstOrNull?.location
          : null,
      teacher: subgroups?.firstOrNull?.name.isEmpty == true
          ? subgroups?.firstOrNull?.teacher
          : null,
      borderColor: borderColor,
      subgroups: subgroups?.where((sg) => sg.name.isNotEmpty).toList(),
    );
  }

  /// Get color based on class type
  static Color getColorByType(String? type) {
    switch (type?.toLowerCase()) {
      case 'lecture':
      case 'лекция':
        return Colors.cyan;
      case 'practice':
      case 'практика':
        return Colors.blue;
      case 'lab':
      case 'лабораторная':
        return Colors.cyan;
      case 'seminar':
      case 'семинар':
        return Colors.orange;
      default:
        return Colors.cyan;
    }
  }

  /// Build day section with classes
  static Widget buildDaySection(
    BuildContext context,
    DayScheduleModel daySchedule, {
    required Color Function(String? type) colorResolver,
    required DateTime date,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          daySchedule.day,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        ...daySchedule.classes.map((classItem) {
          final color = colorResolver(classItem.type);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: buildScheduleItem(classItem, borderColor: color, date: date),
          );
        }),
      ],
    );
  }
}
