import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../config/app_config.dart';
import '../utils/logger.dart';

/// FCM is used only for delivery. The LMS API remains the source of truth for
/// notification history and device registration.
class FirebaseNotificationService {
  FirebaseNotificationService._();
  static final FirebaseNotificationService instance =
      FirebaseNotificationService._();

  final StreamController<RemoteMessage> _foregroundMessages =
      StreamController<RemoteMessage>.broadcast();
  final StreamController<RemoteMessage> _openedMessages =
      StreamController<RemoteMessage>.broadcast();
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _messageSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;
  // Nullable here means Firebase client settings are not configured yet.
  late FirebaseMessaging? _messaging;
  RemoteMessage? _pendingOpenedMessage;
  bool _signedIn = false;
  bool _initialized = false;

  Stream<RemoteMessage> get foregroundMessages => _foregroundMessages.stream;
  Stream<RemoteMessage> get openedMessages async* {
    final pending = _pendingOpenedMessage;
    if (pending != null) {
      _pendingOpenedMessage = null;
      yield pending;
    }
    yield* _openedMessages.stream;
  }

  bool get isAvailable => _initialized;

  /// Returns false when Firebase options have not been configured. This keeps
  /// the rest of the LMS app available while push setup is pending.
  Future<bool> initialize() async {
    if (_initialized) return true;
    final options = _firebaseOptionsFromEnvironment();
    if (options == null) {
      AppLogger.warning(
        'Push notifications are not configured; Firebase environment values are missing',
        category: LogCategory.backend,
      );
      return false;
    }
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: options);
      }
      _messaging = FirebaseMessaging.instance;
      _messageSubscription = FirebaseMessaging.onMessage.listen(
        _foregroundMessages.add,
      );
      _openedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
        _openedMessages.add,
      );
      final initialMessage = await _messaging!.getInitialMessage();
      if (initialMessage != null) _pendingOpenedMessage = initialMessage;
      // The LMS /me/device API accepts a legacy FCM token. Firebase Messaging
      // 17 deprecates this stream in favor of Firebase Installation IDs, which
      // cannot be sent as an FCM delivery token to this backend contract.
      // ignore: deprecated_member_use
      _tokenSubscription = _messaging!.onTokenRefresh.listen((token) {
        if (_signedIn) unawaited(_registerTokenSafely(token));
      });
      _initialized = true;
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(
        'Firebase Messaging initialization failed',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.backend,
      );
      return false;
    }
  }

  /// Tracks auth state without prompting for OS permission during login.
  Future<void> setSignedIn(bool signedIn) async {
    _signedIn = signedIn;
    if (!signedIn || !_initialized) return;
    try {
      final settings = await _messaging!.getNotificationSettings();
      if (_isAuthorized(settings.authorizationStatus)) {
        // ignore: deprecated_member_use
        final token = await _messaging!.getToken();
        if (token != null) await _registerToken(token);
      }
    } catch (error, stackTrace) {
      AppLogger.error(
        'Could not register the notification device',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.backend,
      );
    }
  }

  /// Called from a user initiated notification setting action.
  Future<AuthorizationStatus> requestPermissionAndRegister() async {
    if (!_initialized) {
      throw StateError('Firebase Messaging is not configured.');
    }
    final settings = await _messaging!.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    if (_isAuthorized(settings.authorizationStatus) && _signedIn) {
      // ignore: deprecated_member_use
      final token = await _messaging!.getToken(
        vapidKey:
            kIsWeb ? dotenv.get('FIREBASE_WEB_VAPID_KEY', fallback: '') : null,
      );
      if (token != null) await _registerToken(token);
    }
    return settings.authorizationStatus;
  }

  Future<AuthorizationStatus?> currentPermission() async {
    if (!_initialized) return null;
    return (await _messaging!.getNotificationSettings()).authorizationStatus;
  }

  Future<void> _registerToken(String token) async {
    if (!_signedIn) return;
    final platform = switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS || TargetPlatform.macOS => 'ios',
      _ when kIsWeb => 'web',
      _ => null,
    };
    if (platform == null) return;
    await AppConfig.dio.put<void>(
      '/me/device',
      data: {'token': token, 'platform': platform},
    );
  }

  Future<void> _registerTokenSafely(String token) async {
    try {
      await _registerToken(token);
    } catch (error, stackTrace) {
      AppLogger.error(
        'Could not update the notification device token',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.backend,
      );
    }
  }

  bool _isAuthorized(AuthorizationStatus status) =>
      status == AuthorizationStatus.authorized ||
      status == AuthorizationStatus.provisional;

  FirebaseOptions? _firebaseOptionsFromEnvironment() {
    final apiKey = dotenv.get('FIREBASE_API_KEY', fallback: '');
    final appId = dotenv.get('FIREBASE_APP_ID', fallback: '');
    final senderId = dotenv.get('FIREBASE_MESSAGING_SENDER_ID', fallback: '');
    final projectId = dotenv.get('FIREBASE_PROJECT_ID', fallback: '');
    if ([apiKey, appId, senderId, projectId].any((value) => value.isEmpty)) {
      return null;
    }
    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: senderId,
      projectId: projectId,
      storageBucket: _optionalEnvironmentValue('FIREBASE_STORAGE_BUCKET'),
      iosBundleId: _optionalEnvironmentValue('FIREBASE_IOS_BUNDLE_ID'),
    );
  }

  String? _optionalEnvironmentValue(String key) {
    final value = dotenv.get(key, fallback: '');
    return value.isEmpty ? null : value;
  }

  Future<void> dispose() async {
    await _tokenSubscription?.cancel();
    await _messageSubscription?.cancel();
    await _openedSubscription?.cancel();
    await _foregroundMessages.close();
    await _openedMessages.close();
  }
}
