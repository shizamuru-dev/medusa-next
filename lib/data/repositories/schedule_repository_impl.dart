import '../../domain/entities/schedule.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../datasources/remote/remote_data_source.dart';

class ScheduleRepositoryImpl implements ScheduleRepository {
  final RemoteDataSource remoteDataSource;

  ScheduleRepositoryImpl(this.remoteDataSource);

  @override
  Future<Schedule> getGroupSchedule(
    int groupId, {
    String? week,
    bool forceRefresh = false,
  }) async {
    final model = await remoteDataSource.getGroupSchedule(
      groupId,
      week: week,
      forceRefresh: forceRefresh,
    );
    return model.toEntity();
  }

  @override
  Future<Schedule> getCurrentGroupSchedule(int groupId, {String? week}) async {
    final model = await remoteDataSource.getCurrentGroupSchedule(
      groupId,
      week: week,
    );
    return model.toEntity();
  }

  @override
  Future<Schedule> refreshGroupSchedule(
    int groupId, {
    String? week,
    String? authorization,
  }) async {
    final model = await remoteDataSource.refreshGroupSchedule(
      groupId,
      week: week,
      authorization: authorization,
    );
    return model.toEntity();
  }

  @override
  Future<Schedule> getTeacherSchedule(int teacherId) async {
    final model = await remoteDataSource.getTeacherSchedule(teacherId);
    return model.toEntity();
  }

  @override
  Future<Schedule> getAuditoriumSchedule(
    String auditoriumId, {
    String? week,
  }) async {
    final model = await remoteDataSource.getAuditoriumSchedule(
      auditoriumId,
      week: week,
    );
    return model.toEntity();
  }
}
