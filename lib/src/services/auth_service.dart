import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';
import '../utils/utils.dart';

/// Authentication against the LMS API. Tokens are kept in platform secure storage.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _accessKey = 'lms.access_token';
  static const _refreshKey = 'lms.refresh_token';
  static const _userKey = 'lms.current_user';
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions.defaultOptions,
  );
  final StreamController<Map<String, dynamic>?> _authChanges =
      StreamController<Map<String, dynamic>?>.broadcast();
  Map<String, dynamic>? _currentUser;

  Stream<Map<String, dynamic>?> get authStateChanges async* {
    yield await _loadUser();
    yield* _authChanges.stream;
  }

  Future<Map<String, dynamic>?> _loadUser() async {
    if (_currentUser != null) return _currentUser;
    final raw = await _storage.read(key: _userKey);
    if (raw == null) return null;
    try {
      _currentUser = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      return _currentUser;
    } on FormatException {
      await _clearCredentials();
      return null;
    }
  }

  FutureEither<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) async =>
      runTask(() async {
        final response = await AppConfig.dio.post<Map<String, dynamic>>(
          '/auth/login',
          data: {
            'email': email,
            'password': password,
            'deviceName': 'Flutter app'
          },
          options: Options(extra: {'skipAuth': true}),
        );
        return _saveAuthResult(response.data!['data'] as Map<String, dynamic>);
      },
          operation: 'auth.login',
          category: LogCategory.auth,
          context: {'method': 'email'},
          requiresNetwork: true);

  FutureEither<Map<String, dynamic>?> signUp({
    required String name,
    required String email,
    required String password,
  }) async =>
      runTask(() async {
        final response = await AppConfig.dio.post<Map<String, dynamic>>(
          '/auth/register',
          data: {
            'name': name,
            'email': email,
            'password': password,
            'deviceName': 'Flutter app',
          },
          options: Options(extra: {'skipAuth': true}),
        );
        return _saveAuthResult(response.data!['data'] as Map<String, dynamic>);
      },
          operation: 'auth.signUp',
          category: LogCategory.auth,
          context: {'method': 'email'},
          requiresNetwork: true);

  Future<Map<String, dynamic>?> _saveAuthResult(
      Map<String, dynamic> data) async {
    final user = Map<String, dynamic>.from(data['user'] as Map);
    await _storage.write(key: _accessKey, value: data['accessToken'] as String);
    await _storage.write(
        key: _refreshKey, value: data['refreshToken'] as String);
    await _storage.write(key: _userKey, value: jsonEncode(user));
    _currentUser = user;
    _authChanges.add(user);
    return user;
  }

  FutureEither<void> forgotPassword({required String email}) async => runTask(
        () async {
          await AppConfig.dio.post<void>(
            '/auth/forgot-password',
            data: {'email': email},
            options: Options(extra: {'skipAuth': true}),
          );
        },
        operation: 'auth.forgotPassword',
        category: LogCategory.auth,
        requiresNetwork: true,
      );

  FutureEither<void> logout() async => runTask(() async {
        final token = await _storage.read(key: _accessKey);
        if (token != null) {
          try {
            await AppConfig.dio.post<void>(
              '/auth/logout',
              options: Options(headers: {'Authorization': 'Bearer $token'}),
            );
          } on DioException catch (error) {
            // Local sign-out must still succeed when the network is unavailable.
            AppLogger.warning('Remote logout failed', error: error);
          }
        }
        await _clearCredentials();
        _currentUser = null;
        _authChanges.add(null);
      }, operation: 'auth.logout', category: LogCategory.auth);

  Future<void> _clearCredentials() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _userKey);
  }

  FutureEither<Map<String, dynamic>?> getCurrentUser() async => runTask(
        _loadUser,
        operation: 'auth.getCurrentUser',
        category: LogCategory.auth,
      );

  Future<String?> get accessToken => _storage.read(key: _accessKey);

  void dispose() => _authChanges.close();
}
