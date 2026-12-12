import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/dio_client.dart';

abstract class PreferencesService {
  Future<void> setGroupNumber(String groupNumber);
  Future<String?> getGroupNumber();

  Future<void> setServerAddress(String address);
  Future<String?> getServerAddress();

  Future<void> setThemeMode(String mode);
  Future<String?> getThemeMode();

  Future<void> setColorScheme(String scheme);
  Future<String?> getColorScheme();

  Future<void> setUseSystemTheme(bool value);
  Future<bool> getUseSystemTheme();

  Future<void> clearAll();
}

class PreferencesServiceImpl implements PreferencesService {
  final SharedPreferences _preferences;

  static const String _groupNumberKey = 'group_number';
  static const String _serverAddressKey = 'server_address';
  static const String _themeModeKey = 'theme_mode';
  static const String _colorSchemeKey = 'color_scheme';
  static const String _useSystemThemeKey = 'use_system_theme';

  PreferencesServiceImpl(this._preferences);

  @override
  Future<void> setGroupNumber(String groupNumber) async {
    await _preferences.setString(_groupNumberKey, groupNumber);
  }

  @override
  Future<String?> getGroupNumber() async {
    return _preferences.getString(_groupNumberKey);
  }

  @override
  Future<void> setServerAddress(String address) async {
    await _preferences.setString(_serverAddressKey, address);
  }

  @override
  Future<String?> getServerAddress() async {
    return _preferences.getString(_serverAddressKey) ??
        defaultServerAddress;
  }

  @override
  Future<void> setThemeMode(String mode) async {
    await _preferences.setString(_themeModeKey, mode);
  }

  @override
  Future<String?> getThemeMode() async {
    return _preferences.getString(_themeModeKey) ?? 'light';
  }

  @override
  Future<void> setColorScheme(String scheme) async {
    await _preferences.setString(_colorSchemeKey, scheme);
  }

  @override
  Future<String?> getColorScheme() async {
    return _preferences.getString(_colorSchemeKey) ?? 'monochrome';
  }

  @override
  Future<void> setUseSystemTheme(bool value) async {
    await _preferences.setBool(_useSystemThemeKey, value);
  }

  @override
  Future<bool> getUseSystemTheme() async {
    return _preferences.getBool(_useSystemThemeKey) ?? false;
  }

  @override
  Future<void> clearAll() async {
    await Future.wait([
      _preferences.remove(_groupNumberKey),
      _preferences.remove(_serverAddressKey),
      _preferences.remove(_themeModeKey),
      _preferences.remove(_colorSchemeKey),
      _preferences.remove(_useSystemThemeKey),
    ]);
  }
}
