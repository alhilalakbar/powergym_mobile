import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/features/authentication/data/repositories/auth_repository.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_controller.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_state.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(tokenStorageProvider),
  ),
);
final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
