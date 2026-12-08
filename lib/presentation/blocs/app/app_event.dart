part of 'app_bloc.dart';

abstract class AppEvent extends Equatable {
  const AppEvent();

  @override
  List<Object?> get props => [];
}

class AppInitialize extends AppEvent {
  const AppInitialize();
}

class SetTheme extends AppEvent {
  final ThemeMode themeMode;

  const SetTheme(this.themeMode);

  @override
  List<Object?> get props => [themeMode];
}

class SetColorScheme extends AppEvent {
  final AppColorScheme colorScheme;

  const SetColorScheme(this.colorScheme);

  @override
  List<Object?> get props => [colorScheme];
}

class SetGroupNumber extends AppEvent {
  final String groupNumber;

  const SetGroupNumber(this.groupNumber);

  @override
  List<Object?> get props => [groupNumber];
}

class SetServerAddress extends AppEvent {
  final String serverAddress;

  const SetServerAddress(this.serverAddress);

  @override
  List<Object?> get props => [serverAddress];
}

class LoadSchedule extends AppEvent {
  const LoadSchedule();
}
