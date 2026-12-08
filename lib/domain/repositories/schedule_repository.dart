import '../entities/schedule.dart';

abstract class ScheduleRepository {
  Future<Schedule> getGroupSchedule(
    int groupId, {
    String? week,
    bool forceRefresh = false,
  });
  Future<Schedule> getCurrentGroupSchedule(int groupId, {String? week});
  Future<Schedule> refreshGroupSchedule(
    int groupId, {
    String? week,
    String? authorization,
  });
  Future<Schedule> getTeacherSchedule(int teacherId);
  Future<Schedule> getAuditoriumSchedule(String auditoriumId, {String? week});
}
