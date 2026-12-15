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
        type: previous.type == lesson.type ? previous.type : 'по подгруппам',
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
            type: sg.type,
          ),
        )
        .toList();
    final subgroupColors = subgroups
        ?.where((group) => group.name.isNotEmpty)
        .map((group) => getColorByType(group.type ?? classModel.type))
        .toList();

    return ScheduleItemWidget(
      title: classModel.subject,
      time: '${classModel.startTime} - ${classModel.endTime}',
      typeLabel: getTypeLabel(classModel.type),
      location: subgroups?.firstOrNull?.name.isEmpty == true
          ? subgroups?.firstOrNull?.location
          : null,
      teacher: subgroups?.firstOrNull?.name.isEmpty == true
          ? subgroups?.firstOrNull?.teacher
          : null,
      borderColor: borderColor,
      borderGradient:
          subgroupColors != null &&
              subgroupColors.length > 1 &&
              subgroupColors.toSet().length > 1
          ? LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: subgroupColors,
            )
          : null,
      subgroups: subgroups?.where((sg) => sg.name.isNotEmpty).toList(),
    );
  }

  /// Get color based on class type (API mapped values)
  /// Get color based on class type (API mapped values)
  static Color getColorByType(String? type) {
    final t = type?.trim().toLowerCase().replaceAll('ё', 'е');
    switch (t) {
      case 'лекция':
        return const Color(0xFF3B82F6); // синий
      case 'пз':
      case 'лабораторная':
        return const Color(0xFF10B981); // изумрудный
      case 'практика':
        return const Color(0xFF8B5CF6); // фиолетовый
      case 'зачет':
        return const Color(0xFF06B6D4); // бирюзовый
      case 'дифф':
        return const Color(0xFFF97316); // янтарный
      case 'курсовая':
        return const Color(0xFFEAB308); // золотой
      case 'экзамен':
        return const Color(0xFFEF4444); // красный
      case 'квал':
        return const Color(0xFFE11D48); // малиновый
      case 'пересдача':
        return const Color(0xFF991B1B); // тёмно-бордовый
      default:
        return const Color(0xFF64748B); // сланцевый серый
    }
  }

  /// Get human-readable type label (API mapped values)
  static String? getTypeLabel(String? type) {
    final t = type?.trim().toLowerCase();
    switch (t) {
      case 'лекция':
        return 'Лекция';
      case 'лабораторная':
        return 'Лабораторная';
      case 'пз':
        return 'Практическое занятие';
      case 'практика':
        return 'Практика';
      case 'зачёт':
        return 'Зачёт';
      case 'дифф':
        return 'Дифф. зачёт';
      case 'курсовая':
        return 'Курсовая работа';
      case 'экзамен':
        return 'Экзамен';
      case 'квал':
        return 'Квалификационный экзамен';
      case 'пересдача':
        return 'Пересдача';
      case 'консультация':
        return 'Консультация';
      default:
        return (type == null || type.trim().isEmpty) ? null : type.trim();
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
