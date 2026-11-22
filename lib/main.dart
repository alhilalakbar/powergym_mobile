import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/firebase_options.dart';
import 'package:powergym_mobile/core/router/app_router.dart';
import 'package:powergym_mobile/core/theme/app_theme.dart';
import 'package:powergym_mobile/core/notifications/fcm_providers.dart';
import 'package:powergym_mobile/core/notifications/notification_payload_router.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const ProviderScope(child: PowerGymMobileApp()));
}

class PowerGymMobileApp extends ConsumerStatefulWidget {
  const PowerGymMobileApp({super.key});

  @override
  ConsumerState<PowerGymMobileApp> createState() =>
      _PowerGymMobileAppState();
}

class _PowerGymMobileAppState
    extends ConsumerState<PowerGymMobileApp> {
  @override
  void initState() {
    super.initState();

    ref.listenManual(
      authControllerProvider,
      (previous, next) {
        if (next.isAuthenticated) {
          unawaited(_initializeFcm());
        }
      },
      fireImmediately: true,
    );
  }

  Future<void> _initializeFcm() async {
    try {
      final service = ref.read(fcmServiceProvider);
      final router = ref.read(appRouterProvider);

      await service.initialize(
        onOpened: (message) async {
          routePurchaseRequestNotification(message, router);
        },
      );

      await service.registerCurrentToken();
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('FCM initialization failed: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Power Gym',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      routerConfig: router,
    );
  }
}
