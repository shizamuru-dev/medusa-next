import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/di/app_bloc_observer.dart';
import 'core/di/service_locator.dart';
import 'core/network/dio_client.dart';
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
      prefs.getString('server_address') ?? defaultServerAddress;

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
            theme: _buildTheme(appState.colorScheme, Brightness.light),
            darkTheme: _buildTheme(appState.colorScheme, Brightness.dark),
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

  static ThemeData _buildTheme(
    AppColorScheme appScheme,
    Brightness brightness,
  ) {
    final colorScheme = appScheme.isMonochrome
        ? _monochromeScheme(brightness)
        : ColorScheme.fromSeed(
            seedColor: appScheme.primaryColor,
            brightness: brightness,
          );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      primaryColor: colorScheme.primary,
      scaffoldBackgroundColor: colorScheme.surface,
      pageTransitionsTheme: _pageTransitionsTheme,
    );
  }

  static ColorScheme _monochromeScheme(Brightness brightness) {
    const black = Color(0xFF000000);
    const darkGrey = Color(0xFF2B2B2B);
    const grey = Color(0xFF9E9E9E);
    const lightGrey = Color(0xFFE0E0E0);
    const white = Color(0xFFFFFFFF);
    const offWhite = Color(0xFFF5F5F5);
    const nearBlack = Color(0xFF141414);

    if (brightness == Brightness.light) {
      return const ColorScheme(
        brightness: Brightness.light,
        primary: black,
        onPrimary: white,
        primaryContainer: lightGrey,
        onPrimaryContainer: black,
        secondary: darkGrey,
        onSecondary: white,
        secondaryContainer: lightGrey,
        onSecondaryContainer: black,
        tertiary: darkGrey,
        onTertiary: white,
        tertiaryContainer: lightGrey,
        onTertiaryContainer: black,
        error: Color(0xFFB3261E),
        onError: white,
        errorContainer: Color(0xFFF2B8B5),
        onErrorContainer: Color(0xFF410E0B),
        surface: white,
        onSurface: black,
        surfaceContainerHighest: offWhite,
        onSurfaceVariant: darkGrey,
        outline: grey,
        outlineVariant: lightGrey,
        shadow: black,
        inverseSurface: nearBlack,
        onInverseSurface: white,
        inversePrimary: lightGrey,
      );
    }
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: white,
      onPrimary: black,
      primaryContainer: darkGrey,
      onPrimaryContainer: white,
      secondary: lightGrey,
      onSecondary: black,
      secondaryContainer: darkGrey,
      onSecondaryContainer: white,
      tertiary: lightGrey,
      onTertiary: black,
      tertiaryContainer: darkGrey,
      onTertiaryContainer: white,
      error: Color(0xFFF2B8B5),
      onError: Color(0xFF410E0B),
      errorContainer: Color(0xFF8C1D18),
      onErrorContainer: Color(0xFFF2B8B5),
      surface: nearBlack,
      onSurface: white,
      surfaceContainerHighest: darkGrey,
      onSurfaceVariant: lightGrey,
      outline: grey,
      outlineVariant: Color(0xFF444444),
      shadow: black,
      inverseSurface: offWhite,
      onInverseSurface: black,
      inversePrimary: darkGrey,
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
