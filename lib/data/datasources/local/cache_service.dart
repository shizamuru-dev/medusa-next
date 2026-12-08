import 'package:shared_preferences/shared_preferences.dart';

class CacheEntry<T> {
  final T data;
  final DateTime timestamp;

  CacheEntry({required this.data, required this.timestamp});

  bool isExpired(Duration ttl) {
    return DateTime.now().difference(timestamp) > ttl;
  }
}

abstract class LocalCacheDataSource {
  Future<void> cacheSchedule(String key, String jsonData);
  Future<String?> getScheduleCache(String key);
  Future<bool> isScheduleCacheValid(String key, Duration ttl);
  Future<void> clearScheduleCache(String key);
  Future<void> clearAllCache();
}

class LocalCacheDataSourceImpl implements LocalCacheDataSource {
  final SharedPreferences _preferences;

  static const String _schedulePrefix = 'schedule_';
  static const String _timestampSuffix = '_timestamp';

  LocalCacheDataSourceImpl(this._preferences);

  @override
  Future<void> cacheSchedule(String key, String jsonData) async {
    final cacheKey = '$_schedulePrefix$key';
    final timestampKey = '$cacheKey$_timestampSuffix';

    await Future.wait([
      _preferences.setString(cacheKey, jsonData),
      _preferences.setInt(timestampKey, DateTime.now().millisecondsSinceEpoch),
    ]);
  }

  @override
  Future<String?> getScheduleCache(String key) async {
    final cacheKey = '$_schedulePrefix$key';
    return _preferences.getString(cacheKey);
  }

  @override
  Future<bool> isScheduleCacheValid(String key, Duration ttl) async {
    final cacheKey = '$_schedulePrefix$key';
    final timestampKey = '$cacheKey$_timestampSuffix';

    final cachedData = _preferences.getString(cacheKey);
    final timestamp = _preferences.getInt(timestampKey);

    if (cachedData == null || timestamp == null) {
      return false;
    }

    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final isValid = DateTime.now().difference(cacheTime) <= ttl;

    return isValid;
  }

  @override
  Future<void> clearScheduleCache(String key) async {
    final cacheKey = '$_schedulePrefix$key';
    final timestampKey = '$cacheKey$_timestampSuffix';

    await Future.wait([
      _preferences.remove(cacheKey),
      _preferences.remove(timestampKey),
    ]);
  }

  @override
  Future<void> clearAllCache() async {
    final keys = _preferences.getKeys();
    final scheduleKeys = keys.where((k) => k.startsWith(_schedulePrefix));

    for (final key in scheduleKeys) {
      await _preferences.remove(key);
    }
  }
}
