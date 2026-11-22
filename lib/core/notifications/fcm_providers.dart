import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/core/notifications/fcm_service.dart';

final fcmServiceProvider = Provider<FcmService>((ref) {
  final service = FcmService(
    ref.watch(apiClientProvider),
  );

  ref.onDispose(service.dispose);

  return service;
});
