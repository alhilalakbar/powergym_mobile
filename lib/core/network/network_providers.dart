import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/auth/secure_token_storage.dart';
import 'package:powergym_mobile/core/auth/token_storage.dart';
import 'package:powergym_mobile/core/network/api_client.dart';
import 'package:powergym_mobile/core/network/api_config.dart';
import 'package:powergym_mobile/core/network/api_interceptors.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';

final apiConfigProvider = Provider<ApiConfig>((ref) => const ApiConfig());
final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => SecureTokenStorage(),
);
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(ref.watch(apiConfigProvider).options);
  dio.interceptors.add(
    BearerTokenInterceptor(
      ref.watch(tokenStorageProvider),
      onUnauthorized: () =>
          ref.read(authControllerProvider.notifier).handleUnauthorized(),
    ),
  );
  return dio;
});
final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.watch(dioProvider)),
);
