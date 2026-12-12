import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/di/app_bloc_observer.dart';
import 'core/di/service_locator.dart';
import 'core/utils/logger.dart';
import 'presentation/blocs/app/app_bloc.dart';
import 'presentation/blocs/auditorium/auditorium_bloc.dart';
import 'presentation/blocs/schedule/schedule_bloc.dart';
import 'presentation/blocs/teacher/teacher_bloc.dart';
import 'presentation/pages/initial_setup_page.dart';
import 'presentation/pages/schedule_page.dart';
import 'presentation/pages/settings_page.dart';
import 'presentation/widgets/activity_timeout.dart';

const _debugLogsEnabled = bool.fromEnvironment('ENABLE_DEBUG_LOGS');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppLogger.setDebugMode(_debugLogsEnabled);

  // Setup BLoC observer for debug logging
  Bloc.observer = AppBlocObserver();

  AppLogger.info('App initialization started');

  // Load saved API URL from preferences
  final prefs = await SharedPreferences.getInstance();
  final savedServerAddress =
      prefs.getString('server_address') ?? 'http://localhost:8000/api';

  AppLogger.info('Loaded server address: $savedServerAddress');

  await setupServiceLocator(baseUrl: savedServerAddress);

  AppLogger.success('Service locator setup complete');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AppBloc(getIt())..add(const AppInitialize()),
        ),
        BlocProvider(create: (context) => ScheduleBloc(getIt())),
        BlocProvider(create: (context) => TeacherBloc(getIt())),
        BlocProvider(create: (context) => AuditoriumBloc(getIt())),
      ],
      child: BlocBuilder<AppBloc, AppState>(
        builder: (context, appState) {
          return MaterialApp(
            title: 'Medusa Next',
            builder: (context, child) => ActivityTimeout(child: child!),
            theme: ThemeData(
              primaryColor: appState.colorScheme.primaryColor,
              useMaterial3: true,
              brightness: Brightness.light,
              pageTransitionsTheme: _pageTransitionsTheme,
            ),
            darkTheme: ThemeData(
              primaryColor: appState.colorScheme.primaryColor,
              useMaterial3: true,
              brightness: Brightness.dark,
              pageTransitionsTheme: _pageTransitionsTheme,
            ),
            themeMode: appState.themeMode,
            home: appState.groupNumber.isEmpty
                ? const InitialSetupPage()
                : const SchedulePage(),
            routes: {
              '/schedule': (context) => const SchedulePage(),
              '/settings': (context) => const SettingsPage(),
            },
          );
        },
      ),
    );
  }

  static const _pageTransitionsTheme = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
      TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
      TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
      TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
      TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
    },
  );
}
