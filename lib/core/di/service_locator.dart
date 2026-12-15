import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/dio_client.dart';
import '../../data/datasources/local/cache_service.dart';
import '../../data/datasources/remote/remote_data_source.dart';
import '../../data/repositories/auditorium_repository_impl.dart';
import '../../data/repositories/schedule_repository_impl.dart';
import '../../data/repositories/teacher_repository_impl.dart';
import '../../data/services/mail_service.dart';
import '../../data/services/network_service.dart';
import '../../data/services/preferences_service.dart';
import '../../data/services/push_service.dart';
import '../../domain/repositories/auditorium_repository.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../../domain/repositories/teacher_repository.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator({String? baseUrl}) async {
  // Local Storage
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);

  // Network & Connectivity
  getIt.registerSingleton<Connectivity>(Connectivity());
  getIt.registerSingleton<NetworkService>(
    NetworkServiceImpl(getIt<Connectivity>()),
  );

  // Services
  getIt.registerSingleton<LocalCacheDataSource>(
    LocalCacheDataSourceImpl(getIt<SharedPreferences>()),
  );

  getIt.registerSingleton<PreferencesService>(
    PreferencesServiceImpl(getIt<SharedPreferences>()),
  );

  // Network
  getIt.registerSingleton<DioClient>(DioClient(baseUrl: baseUrl));
  getIt.registerSingleton<MailService>(
    MailService(getIt<DioClient>(), getIt<SharedPreferences>()),
  );
  getIt.registerSingleton<PushService>(PushService(getIt<MailService>()));

  // Data Sources
  getIt.registerSingleton<RemoteDataSource>(
    RemoteDataSourceImpl(
      getIt<DioClient>(),
      getIt<LocalCacheDataSource>(),
      getIt<NetworkService>(),
    ),
  );

  // Repositories
  getIt.registerSingleton<TeacherRepository>(
    TeacherRepositoryImpl(getIt<RemoteDataSource>()),
  );

  getIt.registerSingleton<ScheduleRepository>(
    ScheduleRepositoryImpl(getIt<RemoteDataSource>()),
  );

  getIt.registerSingleton<AuditoriumRepository>(
    AuditoriumRepositoryImpl(getIt<RemoteDataSource>()),
  );
}
