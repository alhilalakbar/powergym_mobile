import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/members/data/models/member_models.dart';
import 'package:powergym_mobile/features/members/data/repositories/member_repository.dart';

final memberRepositoryProvider = Provider<MemberRepository>(
  (ref) => MemberRepository(ref.watch(apiClientProvider)),
);

final memberListProvider = FutureProvider.autoDispose
    .family<PageResult<MemberModel>, MemberListQuery>(
      (ref, query) => ref
          .watch(memberRepositoryProvider)
          .members(
            page: query.page,
            search: query.search,
            status: query.status,
          ),
    );

final memberDetailProvider = FutureProvider.autoDispose
    .family<MemberModel, int>(
      (ref, id) => ref.watch(memberRepositoryProvider).member(id),
    );

class MemberListQuery {
  const MemberListQuery({
    this.page = 1,
    this.search = '',
    this.status = 'aktif',
  });
  final int page;
  final String search;
  final String status;
  @override
  bool operator ==(Object other) =>
      other is MemberListQuery &&
      other.page == page &&
      other.search == search &&
      other.status == status;
  @override
  int get hashCode => Object.hash(page, search, status);
}
