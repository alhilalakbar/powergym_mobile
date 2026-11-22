import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/user_management/data/models/user_management_models.dart';
import 'package:powergym_mobile/features/user_management/data/repositories/user_management_repository.dart';

class UserListQuery {
  const UserListQuery({this.page = 1, this.search = ''});
  final int page;
  final String search;

  @override
  bool operator ==(Object other) =>
      other is UserListQuery && other.page == page && other.search == search;
  @override
  int get hashCode => Object.hash(page, search);
}

final userManagementRepositoryProvider = Provider<UserManagementRepository>(
  (ref) => UserManagementRepository(ref.watch(apiClientProvider)),
);

final userListProvider = FutureProvider.autoDispose
    .family<PageResult<UserModel>, UserListQuery>(
      (ref, query) => ref
          .watch(userManagementRepositoryProvider)
          .users(page: query.page, search: query.search),
    );

final userDetailProvider = FutureProvider.autoDispose.family<UserModel, int>(
  (ref, id) => ref.watch(userManagementRepositoryProvider).user(id),
);
