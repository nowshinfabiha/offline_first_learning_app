import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Adds the API access token and performs one serialized refresh on expiry.
class BearerTokenInterceptor extends Interceptor {
  BearerTokenInterceptor({required this.baseUrl});
  final String baseUrl;
  static const _accessKey = 'lms.access_token';
  static const _refreshKey = 'lms.refresh_token';
  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions.defaultOptions,
  );

  Future<String?>? _refreshInFlight;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['skipAuth'] != true) {
      final token = await _secureStorage.read(key: _accessKey);
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        request.extra['retriedAfterRefresh'] == true ||
        request.extra['skipAuth'] == true ||
        request.headers['Authorization'] == null) {
      handler.next(err);
      return;
    }
    try {
      _refreshInFlight ??= _refresh();
      final token = await _refreshInFlight;
      _refreshInFlight = null;
      if (token == null) {
        handler.next(err);
        return;
      }
      final response = await Dio().fetch<dynamic>(request.copyWith(
        headers: {...request.headers, 'Authorization': 'Bearer $token'},
        extra: {...request.extra, 'retriedAfterRefresh': true},
      ));
      handler.resolve(response);
    } catch (_) {
      _refreshInFlight = null;
      handler.next(err);
    }
  }

  Future<String?> _refresh() async {
    final refreshToken = await _secureStorage.read(key: _refreshKey);
    if (refreshToken == null) return null;
    // Bare Dio prevents the expired access token from contaminating refresh.
    final dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json'
      },
    ));
    final response = await dio.post<Map<String, dynamic>>(
      '/auth/refresh',
      data: {'refreshToken': refreshToken},
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    final accessToken = data['accessToken'] as String;
    await _secureStorage.write(key: _accessKey, value: accessToken);
    await _secureStorage.write(
        key: _refreshKey, value: data['refreshToken'] as String);
    return accessToken;
  }
}
