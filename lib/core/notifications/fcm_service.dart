import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:powergym_mobile/firebase_options.dart';
import 'package:powergym_mobile/core/network/api_client.dart';

@pragma('vm:entry-point')
Future<void> firebaseBackgroundMessageHandler(
  RemoteMessage message,
) async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

class FcmService {
  FcmService(this._api);

  final ApiClient _api;

  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;

  final _openedController = StreamController<RemoteMessage>.broadcast();

  Stream<RemoteMessage> get openedMessages => _openedController.stream;

  bool _ready = false;
  bool _tokenRegistered = false;

  Future<void>? _initializing;
  Future<void>? _registering;


  Future<void> initialize({
    required Future<void> Function(RemoteMessage) onOpened,
  }) async {
    if (_ready) return;

    if (_initializing != null) {
      await _initializing;
      return;
    }

    final future = _initialize(onOpened);
    _initializing = future;

    try {
      await future;
    } finally {
      _initializing = null;
    }
  }

  Future<void> _initialize(
    Future<void> Function(RemoteMessage) onOpened,
  ) async {
    try {
      if (Firebase.apps.isEmpty) {
        throw StateError(
          'Firebase has not been initialized by main.dart',
        );
      }

      FirebaseMessaging.onBackgroundMessage(
        firebaseBackgroundMessageHandler,
      );

      _openedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
        (message) async {
          await onOpened(message);
        },
        onError: (Object error, StackTrace stackTrace) {
          _logError('Notification opened handler failed', error, stackTrace);
        },
      );

      _ready = true;

      final initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();

      if (initialMessage != null) {
        await onOpened(initialMessage);
      }
    } on FirebaseException catch (error, stackTrace) {
      _logError('FCM initialization failed', error, stackTrace);

      await _cancelMessageSubscriptions();
      _ready = false;
    } catch (error, stackTrace) {
      _logError('FCM initialization failed', error, stackTrace);

      await _cancelMessageSubscriptions();
      _ready = false;
    }
  }


  Future<void> registerCurrentToken() async {
    if (!_ready || _tokenRegistered) return;

    if (_registering != null) {
      await _registering;
      return;
    }

    final future = _registerToken();
    _registering = future;

    try {
      await future;
    } finally {
      _registering = null;
    }
  }

  Future<void> _registerToken() async {
    try {
      final permission =
          await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: false,
        sound: true,
        provisional: false,
      );

      if (permission.authorizationStatus ==
              AuthorizationStatus.denied ||
          permission.authorizationStatus ==
              AuthorizationStatus.notDetermined) {
        return;
      }

      final token = await FirebaseMessaging.instance.getToken();

      if (token == null || token.isEmpty) return;

      await _register(token);

      _tokenRegistered = true;

      await _tokenSubscription?.cancel();

      _tokenSubscription =
          FirebaseMessaging.instance.onTokenRefresh.listen(
        (newToken) {
          unawaited(
            _register(newToken).catchError(
              (Object error, StackTrace stackTrace) {
                _logError(
                  'FCM token refresh registration failed',
                  error,
                  stackTrace,
                );
              },
            ),
          );
        },
        onError: (Object error, StackTrace stackTrace) {
          _logError('FCM token refresh stream failed', error, stackTrace);
        },
      );
    } on FirebaseException catch (error, stackTrace) {
      _logError('FCM token registration failed', error, stackTrace);
    } catch (error, stackTrace) {
      _logError('FCM token registration failed', error, stackTrace);
    }
  }


  Future<void> _register(String token) async {
    await _api.post<Object?>(
      'notifications/device-token',
      data: {
        'token': token,
        'platform': 'android',
      },
    );
  }


  Future<void> revokeCurrentToken() async {
    if (!_ready) return;

    try {
      final token = await FirebaseMessaging.instance.getToken();

      if (token != null && token.isNotEmpty) {
        await _api.delete<Object?>(
          'notifications/device-token',
          data: {
            'token': token,
          },
        );
      }
    } catch (error, stackTrace) {
      _logError('FCM token revocation failed', error, stackTrace);
    } finally {
      _tokenRegistered = false;

      await _tokenSubscription?.cancel();
      _tokenSubscription = null;
    }
  }

  Future<void> _cancelMessageSubscriptions() async {
    await _openedSubscription?.cancel();
    _openedSubscription = null;
  }

  Future<void> dispose() async {
    await _tokenSubscription?.cancel();
    await _cancelMessageSubscriptions();
    await _openedController.close();
  }

  void _logError(
    String message,
    Object error,
    StackTrace stackTrace,
  ) {
    if (!kDebugMode) return;

    debugPrint('$message: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}
