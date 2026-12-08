import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/error/failures.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/utils/logger.dart';
import '../../models/auditorium_model.dart';
import '../../models/schedule_model.dart';
import '../../models/teacher_model.dart';
import '../../services/network_service.dart';
import '../local/cache_service.dart';

abstract class RemoteDataSource {
  // Mail endpoints
  Future<Map<String, dynamic>> connectMail({
    required String userId,
    required String email,
    required String password,
    String? fcmToken,
  });

  Future<Map<String, dynamic>> registerDevice({
    required String userId,
    required String fcmToken,
  });

  Future<Map<String, dynamic>> disconnectMail(String userId);

  // Health check
  Future<Map<String, dynamic>> healthCheck();

  // Teacher endpoints
  Future<int> getTeacherId(String name);

  Future<List<TeacherModel>> searchTeachers(String query);

  Future<ScheduleModel> getTeacherSchedule(int teacherId);

  // Week endpoints
  Future<String> getWeek({String? action, String? week});

  // Group schedule endpoints
  Future<ScheduleModel> getGroupSchedule(
    int groupId, {
    String? week,
    bool forceRefresh = false,
  });

  Future<ScheduleModel> getCurrentGroupSchedule(int groupId, {String? week});

  Future<ScheduleModel> refreshGroupSchedule(
    int groupId, {
    String? week,
    String? authorization,
  });

  // Auditorium endpoints
  Future<List<AuditoriumModel>> getAuditoriums();

  Future<ScheduleModel> getAuditoriumSchedule(
    String auditoriumId, {
    String? week,
  });
}

class RemoteDataSourceImpl implements RemoteDataSource {
  final DioClient _dioClient;
  final LocalCacheDataSource _cacheDataSource;

  static const Duration _scheduleCacheTTL = Duration(hours: 3);

  RemoteDataSourceImpl(
    this._dioClient,
    this._cacheDataSource,
    NetworkService _,
  );

  @override
  Future<Map<String, dynamic>> connectMail({
    required String userId,
    required String email,
    required String password,
    String? fcmToken,
  }) async {
    try {
      AppLogger.repositoryCall(
        'RemoteDataSource',
        'connectMail',
        parameters: {'userId': userId, 'email': email},
      );
      final response = await _dioClient.post(
        '/mail/connect',
        data: {
          'user_id': userId,
          'email': email,
          'password': password,
          'fcm_token': ?fcmToken,
        },
      );
      AppLogger.success('Mail connected for user: $userId', tag: 'Repository');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      AppLogger.error(
        'Failed to connect mail for user: $userId',
        tag: 'Repository',
        error: e,
      );
      throw _handleDioError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> registerDevice({
    required String userId,
    required String fcmToken,
  }) async {
    try {
      AppLogger.repositoryCall(
        'RemoteDataSource',
        'registerDevice',
        parameters: {'userId': userId, 'fcmToken': fcmToken},
      );
      final response = await _dioClient.post(
        '/mail/device/token',
        data: {'user_id': userId, 'fcm_token': fcmToken},
      );
      AppLogger.success(
        'Device registered for user: $userId',
        tag: 'Repository',
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      AppLogger.error(
        'Failed to register device for user: $userId',
        tag: 'Repository',
        error: e,
      );
      throw _handleDioError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> disconnectMail(String userId) async {
    try {
      AppLogger.repositoryCall(
        'RemoteDataSource',
        'disconnectMail',
        parameters: {'userId': userId},
      );
      final response = await _dioClient.delete('/mail/disconnect/$userId');
      AppLogger.success(
        'Mail disconnected for user: $userId',
        tag: 'Repository',
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      AppLogger.error(
        'Failed to disconnect mail for user: $userId',
        tag: 'Repository',
        error: e,
      );
      throw _handleDioError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> healthCheck() async {
    try {
      AppLogger.repositoryCall('RemoteDataSource', 'healthCheck');
      final response = await _dioClient.get('/health');
      AppLogger.success('Health check passed', tag: 'Repository');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      AppLogger.warning('Health check failed', tag: 'Repository');
      throw _handleDioError(e);
    }
  }

  @override
  Future<int> getTeacherId(String name) async {
    try {
      AppLogger.repositoryCall(
        'RemoteDataSource',
        'getTeacherId',
        parameters: {'name': name},
      );
      final response = await _dioClient.get(
        '/teachers',
        queryParameters: {'name': name},
      );
      final teacherId = response.data['teacher_id'] as int;
      AppLogger.success(
        'Found teacher ID: $teacherId for name: $name',
        tag: 'Repository',
      );
      return teacherId;
    } on DioException catch (e) {
      AppLogger.error(
        'Failed to get teacher ID for name: $name',
        tag: 'Repository',
        error: e,
      );
      throw _handleDioError(e);
    }
  }

  @override
  Future<List<TeacherModel>> searchTeachers(String query) async {
    try {
      AppLogger.repositoryCall(
        'RemoteDataSource',
        'searchTeachers',
        parameters: {'query': query},
      );
      final response = await _dioClient.get(
        '/teachers/search',
        queryParameters: {'query': query},
      );
      final teachers = (response.data['teachers'] as List)
          .map((e) => TeacherModel.fromJson(e as Map<String, dynamic>))
          .toList();
      AppLogger.success(
        'Found ${teachers.length} teachers for query: $query',
        tag: 'Repository',
      );
      return teachers;
    } on DioException catch (e) {
      AppLogger.error(
        'Failed to search teachers for query: $query',
        tag: 'Repository',
        error: e,
      );
      throw _handleDioError(e);
    }
  }

  @override
  Future<ScheduleModel> getTeacherSchedule(int teacherId) async {
    try {
      AppLogger.repositoryCall(
        'RemoteDataSource',
        'getTeacherSchedule',
        parameters: {'teacherId': teacherId},
      );
      final response = await _dioClient.get('/teachers/$teacherId/schedules');
      AppLogger.success(
        'Retrieved teacher schedule for ID: $teacherId',
        tag: 'Repository',
      );
      return ScheduleModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      AppLogger.error(
        'Failed to get teacher schedule for ID: $teacherId',
        tag: 'Repository',
        error: e,
      );
      throw _handleDioError(e);
    }
  }

  @override
  Future<String> getWeek({String? action, String? week}) async {
    try {
      AppLogger.repositoryCall(
        'RemoteDataSource',
        'getWeek',
        parameters: {'action': ?action, 'week': ?week},
      );
      final response = await _dioClient.get(
        '/weeks',
        queryParameters: {'action': ?action, 'week': ?week},
      );
      final weekStr = response.data['week'] as String;
      AppLogger.success('Retrieved week: $weekStr', tag: 'Repository');
      return weekStr;
    } on DioException catch (e) {
      AppLogger.error('Failed to get week', tag: 'Repository', error: e);
      throw _handleDioError(e);
    }
  }

  @override
  Future<ScheduleModel> getGroupSchedule(
    int groupId, {
    String? week,
    bool forceRefresh = false,
  }) async {
    final cacheKey = 'group_${groupId}_week_${week ?? "current"}';

    try {
      AppLogger.repositoryCall(
        'RemoteDataSource',
        'getGroupSchedule',
        parameters: {'groupId': groupId, 'week': ?week},
      );

      // Try to get from cache first if it's still valid
      final isCacheValid = await _cacheDataSource.isScheduleCacheValid(
        cacheKey,
        _scheduleCacheTTL,
      );

      if (isCacheValid && !forceRefresh) {
        final cachedJson = await _cacheDataSource.getScheduleCache(cacheKey);
        if (cachedJson != null) {
          AppLogger.success(
            'Retrieved group schedule from cache for group: $groupId',
            tag: 'Repository',
          );
          return ScheduleModel.fromJson(
            jsonDecode(cachedJson) as Map<String, dynamic>,
          );
        }
      }

      // Try to fetch from API
      AppLogger.debug(
        'Fetching group schedule from API for group: $groupId',
        tag: 'Repository',
      );
      final response = await _dioClient.get(
        '/groups/$groupId/schedules',
        queryParameters: {'week': ?week},
      );

      final schedule = ScheduleModel.fromJson(
        response.data as Map<String, dynamic>,
      );

      // Cache the result
      await _cacheDataSource.cacheSchedule(cacheKey, jsonEncode(response.data));
      AppLogger.success(
        'Cached group schedule for group: $groupId',
        tag: 'Repository',
      );

      return schedule;
    } on DioException catch (e) {
      // If network error, try to get from cache (even if expired)
      final isNetworkError =
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.badCertificate ||
          e.type == DioExceptionType.unknown;

      if (isNetworkError) {
        final cachedJson = await _cacheDataSource.getScheduleCache(cacheKey);
        if (cachedJson != null) {
          AppLogger.warning(
            'Using expired cache for group: $groupId due to network error',
            tag: 'Repository',
          );
          // Return cached data with a flag indicating it's from cache
          final schedule = ScheduleModel.fromJson(
            jsonDecode(cachedJson) as Map<String, dynamic>,
          );
          // Mark as cached (this will be shown to user)
          return schedule.copyWith(isCached: true);
        }
      }

      AppLogger.error(
        'Failed to get group schedule for group: $groupId',
        tag: 'Repository',
        error: e,
      );
      throw _handleDioError(e);
    }
  }

  @override
  Future<ScheduleModel> getCurrentGroupSchedule(
    int groupId, {
    String? week,
  }) async {
    return getGroupSchedule(groupId, week: week);
  }

  @override
  Future<ScheduleModel> refreshGroupSchedule(
    int groupId, {
    String? week,
    String? authorization,
  }) async {
    final cacheKey = 'group_${groupId}_week_${week ?? "current"}';

    try {
      AppLogger.repositoryCall(
        'RemoteDataSource',
        'refreshGroupSchedule',
        parameters: {'groupId': groupId, 'week': ?week},
      );

      final response = await _dioClient.post(
        '/groups/$groupId/schedules/refresh',
        queryParameters: {'week': ?week},
        options: Options(headers: {'authorization': ?authorization}),
      );

      final schedule = ScheduleModel.fromJson(
        response.data as Map<String, dynamic>,
      );

      // Update cache with fresh data
      await _cacheDataSource.cacheSchedule(cacheKey, jsonEncode(response.data));
      AppLogger.success(
        'Refreshed and cached group schedule for group: $groupId',
        tag: 'Repository',
      );

      return schedule;
    } on DioException catch (e) {
      AppLogger.error(
        'Failed to refresh group schedule for group: $groupId',
        tag: 'Repository',
        error: e,
      );
      throw _handleDioError(e);
    }
  }

  @override
  Future<List<AuditoriumModel>> getAuditoriums() async {
    try {
      AppLogger.repositoryCall('RemoteDataSource', 'getAuditoriums');
      final response = await _dioClient.get('/auditoriums');
      final auditoriums = (response.data['auditoriums'] as List)
          .map((e) => AuditoriumModel.fromJson(e as Map<String, dynamic>))
          .toList();
      AppLogger.success(
        'Retrieved ${auditoriums.length} auditoriums',
        tag: 'Repository',
      );
      return auditoriums;
    } on DioException catch (e) {
      AppLogger.error('Failed to get auditoriums', tag: 'Repository', error: e);
      throw _handleDioError(e);
    }
  }

  @override
  Future<ScheduleModel> getAuditoriumSchedule(
    String auditoriumId, {
    String? week,
  }) async {
    final cacheKey = 'auditorium_${auditoriumId}_week_${week ?? "current"}';

    try {
      AppLogger.repositoryCall(
        'RemoteDataSource',
        'getAuditoriumSchedule',
        parameters: {'auditoriumId': auditoriumId, 'week': ?week},
      );

      // Try to get from cache first if it's still valid
      final isCacheValid = await _cacheDataSource.isScheduleCacheValid(
        cacheKey,
        _scheduleCacheTTL,
      );

      if (isCacheValid) {
        final cachedJson = await _cacheDataSource.getScheduleCache(cacheKey);
        if (cachedJson != null) {
          AppLogger.success(
            'Retrieved auditorium schedule from cache for auditorium: $auditoriumId',
            tag: 'Repository',
          );
          return ScheduleModel.fromJson(
            jsonDecode(cachedJson) as Map<String, dynamic>,
          );
        }
      }

      // Try to fetch from API
      AppLogger.debug(
        'Fetching auditorium schedule from API for auditorium: $auditoriumId',
        tag: 'Repository',
      );
      final response = await _dioClient.get(
        '/auditoriums/$auditoriumId/schedules',
        queryParameters: {'week': ?week},
      );

      final schedule = ScheduleModel.fromJson(
        response.data as Map<String, dynamic>,
      );

      // Cache the result
      await _cacheDataSource.cacheSchedule(cacheKey, jsonEncode(response.data));
      AppLogger.success(
        'Cached auditorium schedule for auditorium: $auditoriumId',
        tag: 'Repository',
      );

      return schedule;
    } on DioException catch (e) {
      // If network error, try to get from cache (even if expired)
      final isNetworkError =
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.unknown;

      if (isNetworkError) {
        final cachedJson = await _cacheDataSource.getScheduleCache(cacheKey);
        if (cachedJson != null) {
          AppLogger.warning(
            'Using expired cache for auditorium: $auditoriumId due to network error',
            tag: 'Repository',
          );
          final schedule = ScheduleModel.fromJson(
            jsonDecode(cachedJson) as Map<String, dynamic>,
          );
          return schedule.copyWith(isCached: true);
        }
      }

      AppLogger.error(
        'Failed to get auditorium schedule for auditorium: $auditoriumId',
        tag: 'Repository',
        error: e,
      );
      throw _handleDioError(e);
    }
  }

  Failure _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return NetworkFailure('Connection timeout');

      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        switch (statusCode) {
          case 404:
            return NotFoundFailure(
              (e.response?.data['detail'] as String?) ?? 'Not found',
            );
          case 422:
            return ValidationFailure(
              (e.response?.data['detail'] as String?) ?? 'Validation error',
            );
          case 429:
            return RateLimitFailure('Too many requests');
          case 503:
            return ServerFailure('Service unavailable', statusCode: statusCode);
          case 500:
            return ServerFailure(
              (e.response?.data['detail'] as String?) ?? 'Server error',
              statusCode: statusCode,
            );
          default:
            return ServerFailure(
              (e.response?.data['detail'] as String?) ?? 'Server error',
              statusCode: statusCode,
            );
        }

      case DioExceptionType.unknown:
        return NetworkFailure(e.message ?? 'Unknown error');

      default:
        return UnknownFailure(e.message ?? 'An error occurred');
    }
  }
}
