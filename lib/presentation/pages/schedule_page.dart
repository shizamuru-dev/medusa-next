import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/logger.dart';
import '../../data/models/day_schedule_model.dart';
import '../blocs/app/app_bloc.dart';
import '../blocs/schedule/schedule_bloc.dart';
import '../blocs/schedule/schedule_event.dart';
import '../blocs/schedule/schedule_state.dart';
import '../utils/schedule_builder.dart';
import '../utils/schedule_response.dart';
import '../widgets/activity_timeout.dart';
import '../widgets/empty_schedule_widget.dart';

export '../utils/schedule_response.dart' show scheduleDaysFromResponse;

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  int _currentPage = 0;
  ViewMode _viewMode = ViewMode.byDays;
  late DateTime _weekStart;
  bool _searchBackwards = false;

  @override
  void initState() {
    super.initState();
    _weekStart = _getWeekStart(DateTime.now());
    _currentPage = DateTime.now().weekday - 1;
    ActivityTimeout.expired.addListener(_goToToday);
    _loadSchedule();
  }

  @override
  void dispose() {
    ActivityTimeout.expired.removeListener(_goToToday);
    super.dispose();
  }

  void _loadSchedule() {
    final groupId = context.read<AppBloc>().state.groupNumber;
    if (groupId.isNotEmpty) {
      final groupIdInt = int.tryParse(groupId);
      if (groupIdInt != null) {
        context.read<ScheduleBloc>().add(
          FetchGroupScheduleEvent(
            groupIdInt,
            week: _weekParameter(),
            searchBackwards: _searchBackwards,
          ),
        );
      }
    }
  }

  DateTime _getWeekStart(DateTime date) {
    return DateTime(date.year, date.month, date.day - date.weekday + 1);
  }

  String _weekParameter() {
    String format(DateTime date) =>
        '${date.day.toString().padLeft(2, '0')}'
        '${date.month.toString().padLeft(2, '0')}'
        '${date.year.toString().padLeft(4, '0')}';
    return '${format(_weekStart)}${format(_weekStart.add(const Duration(days: 6)))}';
  }

  String _formatWeekRange() {
    final weekEnd = _weekStart.add(const Duration(days: 6));
    if (_weekStart.month != weekEnd.month || _weekStart.year != weekEnd.year) {
      return '${_weekStart.day} ${_getMonthName(_weekStart.month)} – ${weekEnd.day} ${_getMonthName(weekEnd.month)}';
    }
    return '${_weekStart.day}–${weekEnd.day} ${_getMonthName(weekEnd.month)}';
  }

  String _getMonthName(int month) {
    const months = [
      'янв',
      'фев',
      'мар',
      'апр',
      'май',
      'июн',
      'июл',
      'авг',
      'сен',
      'окт',
      'ноя',
      'дек',
    ];
    return months[month - 1];
  }

  void _previousWeek() {
    _searchBackwards = true;
    setState(() {
      _weekStart = _weekStart.subtract(const Duration(days: 7));
      _currentPage = 0;
    });
    _loadSchedule();
  }

  void _nextWeek() {
    _searchBackwards = false;
    setState(() {
      _weekStart = _weekStart.add(const Duration(days: 7));
      _currentPage = 0;
    });
    _loadSchedule();
  }

  void _goToToday() {
    _searchBackwards = false;
    final today = DateTime.now();
    final weekStart = _getWeekStart(today);
    final weekChanged = weekStart != _weekStart;
    setState(() {
      _weekStart = weekStart;
      _currentPage = today.weekday - 1;
      _viewMode = ViewMode.byDays;
    });
    if (weekChanged) _loadSchedule();
  }

  Future<void> _refreshSchedule() async {
    final groupId = int.tryParse(context.read<AppBloc>().state.groupNumber);
    if (groupId == null) return;
    final bloc = context.read<ScheduleBloc>();
    final completed = bloc.stream.firstWhere(
      (state) => state is! ScheduleLoading,
    );
    bloc.add(
      RefreshGroupScheduleEvent(
        groupId,
        week: _weekParameter(),
        searchBackwards: _searchBackwards,
      ),
    );
    await completed;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AppBloc, AppState>(
      listenWhen: (prev, curr) => prev.groupNumber != curr.groupNumber,
      listener: (context, state) {
        _searchBackwards = false;
        _weekStart = _getWeekStart(DateTime.now());
        _currentPage = DateTime.now().weekday - 1;
        _loadSchedule();
      },
      child: BlocListener<ScheduleBloc, ScheduleState>(
        listener: (context, state) {
          if (state is ScheduleLoaded &&
              state.weekStart != null &&
              state.weekStart != _weekStart) {
            setState(() {
              _weekStart = state.weekStart!;
              final available = _availableDays(state.schedule.schedule);
              _currentPage = available.isEmpty ? 0 : available.first;
            });
          }
        },
        child: BlocBuilder<AppBloc, AppState>(
          builder: (context, appState) {
            return Scaffold(
              appBar: AppBar(
                elevation: 0,
                backgroundColor: Colors.transparent,
                foregroundColor: Theme.of(context).colorScheme.onSurface,
                centerTitle: false,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.settings),
                    onPressed: () {
                      Navigator.pushNamed(context, '/settings');
                    },
                  ),
                ],
              ),
              body: Column(
                children: [
                  _buildWeekSelector(),
                  _buildDaySelector(),
                  Expanded(child: _buildScheduleContent()),
                  _buildBottomNav(),
                ],
              ),
              floatingActionButton: Padding(
                padding: const EdgeInsets.only(bottom: 72),
                child: FloatingActionButton(
                  onPressed: _goToToday,
                  tooltip: 'Сегодня',
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Icon(
                    Icons.today,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWeekSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: _previousWeek,
            padding: EdgeInsets.zero,
          ),
          Expanded(
            child: Center(
              child: Text(
                _formatWeekRange(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: _nextWeek,
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildDaySelector() {
    final days = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
    final today = DateTime.now();

    return BlocBuilder<ScheduleBloc, ScheduleState>(
      builder: (context, state) {
        final available = state is ScheduleLoaded
            ? _availableDays(state.schedule.schedule)
            : <int>[];
        if (!available.contains(_currentPage)) {
          available.add(_currentPage);
          available.sort();
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: available.map((index) {
              final dayDate = _weekStart.add(Duration(days: index));
              final isToday =
                  dayDate.year == today.year &&
                  dayDate.month == today.month &&
                  dayDate.day == today.day;
              final isSelected = index == _currentPage;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _currentPage = index;
                    _viewMode = ViewMode.byDays;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Column(
                    children: [
                      Text(
                        days[index],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? Theme.of(context).colorScheme.onPrimary
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${dayDate.day}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Theme.of(context).colorScheme.onPrimary
                              : (isToday
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  List<int> _availableDays(Map<String, dynamic> data) {
    final days = scheduleDaysFromResponse(data);
    return List.generate(7, (index) => index).where((index) {
      final date = _weekStart.add(Duration(days: index));
      final key = _dateKey(date);
      return days.entries.any(
        (entry) =>
            entry.key.startsWith(key) &&
            classEntries(entry.value).any(
              (item) =>
                  (item['name'] ?? item['subject'] ?? '').toString().isNotEmpty,
            ),
      );
    }).toList();
  }

  String _dateKey(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}.'
      '${date.month.toString().padLeft(2, '0')}.${date.year}';

  Widget _buildScheduleContent() {
    return RefreshIndicator(
      onRefresh: _refreshSchedule,
      child: LayoutBuilder(
        builder: (context, constraints) =>
            BlocBuilder<ScheduleBloc, ScheduleState>(
              builder: (context, state) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.025),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: _buildScheduleState(state, constraints.maxHeight),
                );
              },
            ),
      ),
    );
  }

  Widget _buildScheduleState(ScheduleState state, double height) {
    if (state is ScheduleLoading) {
      return _scrollableMessage(
        const CircularProgressIndicator(),
        height,
        key: const ValueKey('loading'),
      );
    }

    if (state is ScheduleError) {
      return _scrollableMessage(
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Ошибка: ${state.failure}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadSchedule,
              child: const Text('Повторить'),
            ),
          ],
        ),
        height,
        key: const ValueKey('error'),
      );
    }

    if (state is ScheduleLoaded) {
      return _buildScheduleFromData(state.schedule.schedule, height);
    }

    return _scrollableMessage(
      const EmptyScheduleWidget(),
      height,
      key: const ValueKey('empty'),
    );
  }

  Widget _scrollableMessage(Widget child, double height, {Key? key}) =>
      ListView(
        key: key,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: height,
            child: Center(child: child),
          ),
        ],
      );

  Widget _buildScheduleFromData(
    Map<String, dynamic> scheduleData,
    double height,
  ) {
    scheduleData = scheduleDaysFromResponse(scheduleData);
    if (scheduleData.isEmpty) {
      return _scrollableMessage(const EmptyScheduleWidget(), height);
    }

    final days = <DayScheduleModel>[];
    final selected = _currentPage;

    // Парсим данные расписания из Map структуры
    // Данные приходят с ключами вида "30.11.2026 Понедельник (сегодня)"
    // и списками пар вида [{number: 1, time: "8:30 - 10:05", ...}]
    for (final dayKey in scheduleData.keys) {
      final selectedDate = _weekStart.add(Duration(days: selected));
      final dateKey = _dateKey(selectedDate);
      if (_viewMode == ViewMode.byDays && !dayKey.startsWith(dateKey)) {
        continue;
      }
      final dayData = scheduleData[dayKey];

      try {
        final classes = <ClassModel>[];
        for (final classData in classEntries(dayData)) {
          final time = classData['time']?.toString() ?? '';
          final timeParts = time.split(' - ');

          SubgroupDetailModel subgroup(Map<dynamic, dynamic> data) =>
              SubgroupDetailModel(
                name: data['subgroup'] == null
                    ? ''
                    : 'Подгруппа ${data['subgroup']}',
                type: data['type']?.toString(),
                subject: (data['name'] ?? data['subject'])?.toString(),
                room: data['auditory']?.toString(),
                instructor: data['teacher']?.toString(),
              );
          final subgroups = <SubgroupDetailModel>[subgroup(classData)];
          final second = classData['subgroup_2'];
          if (second is Map) subgroups.add(subgroup(second));
          final classModel = ClassModel(
            subject:
                classData['name']?.toString() ??
                classData['subject']?.toString() ??
                '',
            startTime: timeParts.isNotEmpty ? timeParts[0] : '',
            endTime: timeParts.length > 1 ? timeParts[1] : '',
            type: classData['type']?.toString(),
            subgroups: subgroups,
          );

          if (classModel.subject.isNotEmpty) {
            classes.add(classModel);
          }
        }

        if (classes.isNotEmpty) {
          days.add(
            DayScheduleModel(
              day: dayKey,
              date: '',
              classes: ScheduleBuilder.groupSubgroups(classes),
            ),
          );
        }
      } catch (e) {
        AppLogger.error('Error parsing day schedule for $dayKey', error: e);
      }
    }

    if (days.isEmpty) {
      return _scrollableMessage(const EmptyScheduleWidget(), height);
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        ...days.map((day) {
          return Padding(
            key: ValueKey(day.day),
            padding: const EdgeInsets.only(bottom: 20),
            child: ScheduleBuilder.buildDaySection(
              context,
              day,
              colorResolver: ScheduleBuilder.getColorByType,
              date: _weekStart.add(Duration(days: selected)),
            ),
          );
        }),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavButton('По дням', Icons.menu, ViewMode.byDays),
          _buildNavButton('Неделя', Icons.table_rows, ViewMode.byWeek),
        ],
      ),
    );
  }

  Widget _buildNavButton(String label, IconData icon, ViewMode mode) {
    final isActive = _viewMode == mode;
    return GestureDetector(
      onTap: () {
        setState(() {
          _viewMode = mode;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? Theme.of(context).colorScheme.primaryContainer
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isActive
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum ViewMode { byDays, byWeek }
