import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medusa_next/data/models/day_schedule_model.dart';
import 'package:medusa_next/presentation/utils/schedule_builder.dart';

void main() {
  ClassModel lesson(String subject, String group, {String time = '12:20'}) =>
      ClassModel(
        subject: subject,
        startTime: time,
        endTime: '13:55',
        subgroups: [
          SubgroupDetailModel(name: group, subject: subject, room: '101'),
        ],
      );

  testWidgets('simultaneous different subgroup subjects share one card', (
    tester,
  ) async {
    final classes = ScheduleBuilder.groupSubgroups([
      lesson('Алгоритмы', 'Подгруппа 1'),
      lesson('Связь', 'Подгруппа 2'),
    ]);
    expect(classes, hasLength(1));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScheduleBuilder.buildScheduleItem(
            classes.single,
            borderColor: Colors.cyan,
            date: DateTime(2026),
          ),
        ),
      ),
    );
    expect(find.text('По подгруппам'), findsOneWidget);
    await tester.tap(find.text('По подгруппам'));
    await tester.pumpAndSettle();
    expect(find.text('Алгоритмы'), findsOneWidget);
    expect(find.text('Связь'), findsOneWidget);
    expect(find.text('Подгруппа 1'), findsOneWidget);
    expect(find.text('Подгруппа 2'), findsOneWidget);
  });

  test(
    'does not merge ordinary lessons, duplicate groups or different times',
    () {
      final classes = ScheduleBuilder.groupSubgroups([
        lesson('А', 'Подгруппа 1'),
        lesson('Б', 'Подгруппа 1'),
        lesson('В', ''),
        lesson('Г', 'Подгруппа 2', time: '14:00'),
      ]);
      expect(classes, hasLength(4));
    },
  );
}
