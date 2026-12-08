import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../core/network/dio_client.dart';
import '../../../data/services/preferences_service.dart';

part 'app_event.dart';
part 'app_state.dart';

class AppBloc extends Bloc<AppEvent, AppState> {
  final PreferencesService _preferencesService;

  AppBloc(this._preferencesService) : super(const AppState()) {
    on<AppInitialize>(_onAppInitialize);
    on<SetTheme>(_onSetTheme);
    on<SetColorScheme>(_onSetColorScheme);
    on<SetGroupNumber>(_onSetGroupNumber);
    on<SetServerAddress>(_onSetServerAddress);
    on<LoadSchedule>(_onLoadSchedule);
  }

  Future<void> _onAppInitialize(
    AppInitialize event,
    Emitter<AppState> emit,
  ) async {
    try {
      final groupNumber = await _preferencesService.getGroupNumber();
      final serverAddress = await _preferencesService.getServerAddress();
      final themeMode = await _preferencesService.getThemeMode();
      final colorScheme = await _preferencesService.getColorScheme();
      final useSystemTheme = await _preferencesService.getUseSystemTheme();

      final theme = _parseThemeMode(themeMode ?? 'light');
      final scheme = _parseColorScheme(colorScheme ?? 'monochrome');

      emit(
        state.copyWith(
          groupNumber: groupNumber ?? '',
          serverAddress: serverAddress ?? 'https://bsu.glitched.network',
          themeMode: theme,
          colorScheme: scheme,
          useSystemTheme: useSystemTheme,
          isInitialized: true,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isInitialized: true));
    }
  }

  Future<void> _onSetTheme(SetTheme event, Emitter<AppState> emit) async {
    emit(state.copyWith(themeMode: event.themeMode));
    await _preferencesService.setThemeMode(_themeModeToString(event.themeMode));
  }

  Future<void> _onSetColorScheme(
    SetColorScheme event,
    Emitter<AppState> emit,
  ) async {
    emit(state.copyWith(colorScheme: event.colorScheme));
    await _preferencesService.setColorScheme(
      _colorSchemeToString(event.colorScheme),
    );
  }

  Future<void> _onSetGroupNumber(
    SetGroupNumber event,
    Emitter<AppState> emit,
  ) async {
    emit(state.copyWith(groupNumber: event.groupNumber));
    await _preferencesService.setGroupNumber(event.groupNumber);
  }

  Future<void> _onSetServerAddress(
    SetServerAddress event,
    Emitter<AppState> emit,
  ) async {
    emit(state.copyWith(serverAddress: event.serverAddress));
    await _preferencesService.setServerAddress(event.serverAddress);

    // Update DioClient with new base URL
    if (GetIt.instance.isRegistered<DioClient>()) {
      GetIt.instance<DioClient>().updateBaseUrl(event.serverAddress);
    }
  }

  Future<void> _onLoadSchedule(
    LoadSchedule event,
    Emitter<AppState> emit,
  ) async {
    // TODO: Load schedule based on groupNumber and serverAddress
  }

  ThemeMode _parseThemeMode(String mode) {
    switch (mode.toLowerCase()) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.light;
    }
  }

  AppColorScheme _parseColorScheme(String scheme) {
    switch (scheme.toLowerCase()) {
      case 'green':
        return AppColorScheme.green;
      case 'purple':
        return AppColorScheme.purple;
      case 'orange':
        return AppColorScheme.orange;
      case 'red':
        return AppColorScheme.red;
      case 'teal':
        return AppColorScheme.teal;
      default:
        return AppColorScheme.monochrome;
    }
  }

  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
      default:
        return 'light';
    }
  }

  String _colorSchemeToString(AppColorScheme scheme) {
    return scheme.toString().split('.').last;
  }
}
