import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/packages/data/models/membership_package_model.dart';
import 'package:powergym_mobile/features/packages/data/queries/membership_package_query.dart';
import 'package:powergym_mobile/features/packages/data/repositories/membership_package_repository.dart';

final membershipPackageRepositoryProvider = Provider<MembershipPackageRepository>(
  (ref) => MembershipPackageRepository(ref.watch(apiClientProvider)),
);
final packageListProvider = FutureProvider.autoDispose
    .family<PageResult<MembershipPackageModel>, MembershipPackageQuery>(
      (ref, query) => ref.watch(membershipPackageRepositoryProvider).membershipPackages(query),
    );
final packageDetailProvider = FutureProvider.autoDispose
    .family<MembershipPackageModel, int>(
      (ref, id) => ref.watch(membershipPackageRepositoryProvider).membershipPackage(id),
    );
