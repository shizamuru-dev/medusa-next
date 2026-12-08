import 'package:flutter/foundation.dart';

class AppLogger {
  static const String _tag = '[MedusaNext]';
  static bool _debugMode = kDebugMode;

  /// Enable/disable logging
  static void setDebugMode(bool enabled) {
    _debugMode = enabled;
  }

  /// Log info messages
  static void info(String message, {String? tag}) {
    if (!_debugMode) return;
    final prefix = tag != null ? '$_tag[$tag]' : _tag;
    _print('ℹ️  $prefix INFO: $message');
  }

  /// Log success messages
  static void success(String message, {String? tag}) {
    if (!_debugMode) return;
    final prefix = tag != null ? '$_tag[$tag]' : _tag;
    _print('✅ $prefix SUCCESS: $message');
  }

  /// Log warning messages
  static void warning(String message, {String? tag}) {
    if (!_debugMode) return;
    final prefix = tag != null ? '$_tag[$tag]' : _tag;
    _print('⚠️  $prefix WARNING: $message');
  }

  /// Log error messages
  static void error(
    String message, {
    String? tag,
    dynamic error,
    StackTrace? stackTrace,
  }) {
    if (!_debugMode) return;
    final prefix = tag != null ? '$_tag[$tag]' : _tag;
    _print('❌ $prefix ERROR: $message');
    if (error != null) {
      _print('   Exception: $error');
    }
    if (stackTrace != null) {
      _print('   StackTrace: $stackTrace');
    }
  }

  /// Log debug messages
  static void debug(String message, {String? tag}) {
    if (!_debugMode) return;
    final prefix = tag != null ? '$_tag[$tag]' : _tag;
    _print('🐛 $prefix DEBUG: $message');
  }

  /// Log network requests
  static void request(
    String method,
    String url, {
    Map<String, dynamic>? queryParameters,
    dynamic data,
  }) {
    if (!_debugMode) return;
    final separator = '=' * 60;
    _print('📤 $separator');
    _print('📤 [$_tagNetwork] REQUEST');
    _print('📤 Method: $method');
    _print('📤 URL: $url');
    if (queryParameters != null && queryParameters.isNotEmpty) {
      _print('📤 Query Params: $queryParameters');
    }
    if (data != null) {
      _print('📤 Body: $data');
    }
    _print('📤 $separator');
  }

  /// Log network responses
  static void response(
    int statusCode,
    String url,
    dynamic data, {
    int? duration,
  }) {
    if (!_debugMode) return;
    final separator = '=' * 60;
    _print('📥 $separator');
    _print('📥 [$_tagNetwork] RESPONSE');
    _print('📥 Status: $statusCode');
    _print('📥 URL: $url');
    if (duration != null) {
      _print('📥 Duration: ${duration}ms');
    }
    _print('📥 Data: $data');
    _print('📥 $separator');
  }

  /// Log network errors
  static void networkError(
    String method,
    String url,
    int? statusCode,
    String message, {
    dynamic error,
    int? duration,
  }) {
    if (!_debugMode) return;
    final separator = '=' * 60;
    _print('❌ $separator');
    _print('❌ [$_tagNetwork] ERROR');
    _print('❌ Method: $method');
    _print('❌ URL: $url');
    _print('❌ Status: $statusCode');
    _print('❌ Message: $message');
    if (duration != null) {
      _print('❌ Duration: ${duration}ms');
    }
    if (error != null) {
      _print('❌ Error: $error');
    }
    _print('❌ $separator');
  }

  /// Log BLoC events
  static void blocEvent(String blocName, dynamic event) {
    if (!_debugMode) return;
    _print('🔵 [$_tagBloc] EVENT - $blocName: ${event.runtimeType}');
    _print('   Data: $event');
  }

  /// Log BLoC state changes
  static void blocState(String blocName, dynamic state) {
    if (!_debugMode) return;
    _print('🟣 [$_tagBloc] STATE - $blocName: ${state.runtimeType}');
    _print('   Data: $state');
  }

  /// Log repository operations
  static void repositoryCall(
    String repositoryName,
    String methodName, {
    Map<String, dynamic>? parameters,
  }) {
    if (!_debugMode) return;
    _print('📦 [$_tagRepository] $repositoryName.$methodName()');
    if (parameters != null && parameters.isNotEmpty) {
      _print('   Parameters: $parameters');
    }
  }

  static const String _tagNetwork = '$_tag[Network]';
  static const String _tagBloc = '$_tag[BLoC]';
  static const String _tagRepository = '$_tag[Repository]';

  static void _print(String message) {
    // Using debugPrint for better performance in release mode
    debugPrint(message, wrapWidth: 1024);
  }
}
