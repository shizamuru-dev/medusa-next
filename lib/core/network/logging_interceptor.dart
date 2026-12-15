import 'package:dio/dio.dart';

import '../utils/logger.dart';

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.request(
      options.method,
      options.path,
      queryParameters: options.queryParameters.isNotEmpty
          ? options.queryParameters
          : null,
      data:
          options.path.endsWith('/mail/connect') ||
              options.path.endsWith('/mail/device/token')
          ? '[скрыто]'
          : options.data,
    );
    super.onRequest(options, handler);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    AppLogger.response(
      response.statusCode ?? 0,
      response.requestOptions.path,
      response.data,
      duration: response.requestOptions.extra['duration'] as int?,
    );
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.networkError(
      err.requestOptions.method,
      err.requestOptions.path,
      err.response?.statusCode,
      err.message ?? 'Unknown error',
      error: err.error,
      duration: err.requestOptions.extra['duration'] as int?,
    );
    super.onError(err, handler);
  }
}
