import 'package:flutter_test/flutter_test.dart';
import 'package:medusa_next/domain/entities/schedule.dart';
import 'package:medusa_next/domain/repositories/schedule_repository.dart';
import 'package:medusa_next/presentation/blocs/schedule/schedule_bloc.dart';
import 'package:medusa_next/presentation/blocs/schedule/schedule_event.dart';
import 'package:medusa_next/presentation/blocs/schedule/schedule_state.dart';

class FakeRepository implements ScheduleRepository {
  final weeks = <String?>[];

  @override
  Future<Schedule> getGroupSchedule(
    int groupId, {
    String? week,
    bool forceRefresh = false,
  }) async {
    weeks.add(week);
    if (weeks.length < 3) {
      return const Schedule(
        schedule: {
          'schedule': {'day': <Object>[]},
        },
      );
    }
    return const Schedule(
      schedule: {
        'schedule': {
          '18.01.2027 Понедельник': [
            {'name': 'Математика'},
          ],
        },
      },
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('skips empty weeks backwards when navigating backwards', () async {
    final repository = FakeRepository();
    final bloc = ScheduleBloc(repository);
    bloc.add(
      const FetchGroupScheduleEvent(
        1,
        week: '1801202724012027',
        searchBackwards: true,
      ),
    );
    final loaded = await bloc.stream.firstWhere(
      (state) => state is ScheduleLoaded,
    ) as ScheduleLoaded;
    expect(repository.weeks, [
      '1801202724012027',
      '1101202717012027',
      '0401202710012027',
    ]);
    expect(loaded.weekStart, DateTime(2027, 1, 4));
    await bloc.close();
  });

  test('skips empty weeks before emitting a loaded schedule', () async {
    final repository = FakeRepository();
    final bloc = ScheduleBloc(repository);
    final states = <ScheduleState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(const FetchGroupScheduleEvent(1, week: '0401202710012027'));
    final loaded = await bloc.stream.firstWhere(
      (state) => state is ScheduleLoaded,
    ) as ScheduleLoaded;
    expect(repository.weeks, [
      '0401202710012027',
      '1101202717012027',
      '1801202724012027',
    ]);
    expect(loaded.weekStart, DateTime(2027, 1, 18));
    expect(states.whereType<ScheduleLoaded>(), hasLength(1));
    await subscription.cancel();
    await bloc.close();
  });
}
