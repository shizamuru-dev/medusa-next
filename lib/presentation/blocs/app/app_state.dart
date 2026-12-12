part of 'app_bloc.dart';

enum AppColorScheme { monochrome, green, purple, orange, red, teal }

extension AppColorSchemeExtension on AppColorScheme {
  Color get primaryColor {
    switch (this) {
      case AppColorScheme.monochrome:
        return Colors.black;
      case AppColorScheme.green:
        return Colors.green;
      case AppColorScheme.purple:
        return Colors.deepPurple;
      case AppColorScheme.orange:
        return Colors.orange;
      case AppColorScheme.red:
        return Colors.red;
      case AppColorScheme.teal:
        return Colors.teal;
    }
  }

  bool get isMonochrome => this == AppColorScheme.monochrome;

  String get displayName {
    switch (this) {
      case AppColorScheme.monochrome:
        return 'Монохром';
      case AppColorScheme.green:
        return 'Зелёный';
      case AppColorScheme.purple:
        return 'Фиолетовый';
      case AppColorScheme.orange:
        return 'Оранжевый';
      case AppColorScheme.red:
        return 'Красный';
      case AppColorScheme.teal:
        return 'Бирюзовый';
    }
  }
}

class AppState extends Equatable {
  final ThemeMode themeMode;
  final AppColorScheme colorScheme;
  final String groupNumber;
  final String serverAddress;
  final bool useSystemTheme;
  final bool isInitialized;

  const AppState({
    this.themeMode = ThemeMode.light,
    this.colorScheme = AppColorScheme.monochrome,
    this.groupNumber = '',
    this.serverAddress = 'https://bsu.glitched.network',
    this.useSystemTheme = false,
    this.isInitialized = false,
  });

  AppState copyWith({
    ThemeMode? themeMode,
    AppColorScheme? colorScheme,
    String? groupNumber,
    String? serverAddress,
    bool? useSystemTheme,
    bool? isInitialized,
  }) {
    return AppState(
      themeMode: themeMode ?? this.themeMode,
      colorScheme: colorScheme ?? this.colorScheme,
      groupNumber: groupNumber ?? this.groupNumber,
      serverAddress: serverAddress ?? this.serverAddress,
      useSystemTheme: useSystemTheme ?? this.useSystemTheme,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }

  @override
  List<Object?> get props => [
    themeMode,
    colorScheme,
    groupNumber,
    serverAddress,
    useSystemTheme,
    isInitialized,
  ];
}
