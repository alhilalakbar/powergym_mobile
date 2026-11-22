import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/packages/data/models/membership_package_model.dart';
import 'package:powergym_mobile/features/membership_transactions/data/models/membership_transaction_models.dart';
import 'package:powergym_mobile/features/membership_transactions/data/repositories/membership_transaction_repository.dart';

final membershipTransactionRepositoryProvider =
    Provider<MembershipTransactionRepository>(
      (ref) => MembershipTransactionRepository(ref.watch(apiClientProvider)),
    );

class MembershipListQuery {
  const MembershipListQuery({this.page = 1, this.memberId, this.status});
  final int page;
  final int? memberId;
  final String? status;

  @override
  bool operator ==(Object other) =>
      other is MembershipListQuery &&
      other.page == page &&
      other.memberId == memberId &&
      other.status == status;

  @override
  int get hashCode => Object.hash(page, memberId, status);
}

class MembershipPaymentListQuery {
  const MembershipPaymentListQuery({
    this.page = 1,
    this.memberId,
    this.status,
    this.method,
    this.search,
    this.lifecycle = 'berjalan',
  });
  final int page;
  final int? memberId;
  final String? status;
  final String? method;
  final String? search;
  final String lifecycle;

  @override
  bool operator ==(Object other) =>
      other is MembershipPaymentListQuery &&
      other.page == page &&
      other.memberId == memberId &&
      other.status == status &&
      other.method == method &&
      other.search == search &&
      other.lifecycle == lifecycle;

  @override
  int get hashCode =>
      Object.hash(page, memberId, status, method, search, lifecycle);
}

class MemberTransactionHistoryQuery {
  const MemberTransactionHistoryQuery({required this.memberId, this.page = 1});
  final int memberId;
  final int page;

  @override
  bool operator ==(Object other) =>
      other is MemberTransactionHistoryQuery &&
      other.memberId == memberId &&
      other.page == page;

  @override
  int get hashCode => Object.hash(memberId, page);
}

class CashierMembershipPackageQuery {
  const CashierMembershipPackageQuery({this.page = 1, this.search = ''});
  final int page;
  final String search;

  @override
  bool operator ==(Object other) =>
      other is CashierMembershipPackageQuery &&
      other.page == page &&
      other.search == search;

  @override
  int get hashCode => Object.hash(page, search);
}

final membershipListProvider = FutureProvider.autoDispose
    .family<PageResult<MembershipModel>, MembershipListQuery>((ref, query) {
      return ref
          .watch(membershipTransactionRepositoryProvider)
          .memberships(
            page: query.page,
            memberId: query.memberId,
            status: query.status,
          );
    });

final membershipDetailProvider = FutureProvider.autoDispose
    .family<MembershipModel, int>(
      (ref, id) =>
          ref.watch(membershipTransactionRepositoryProvider).membership(id),
    );

final memberMembershipHistoryProvider = FutureProvider.autoDispose
    .family<PageResult<MembershipModel>, MemberTransactionHistoryQuery>(
      (ref, query) => ref
          .watch(membershipTransactionRepositoryProvider)
          .memberMemberships(query.memberId, page: query.page),
    );

final membershipPaymentListProvider = FutureProvider.autoDispose
    .family<PageResult<MembershipPaymentModel>, MembershipPaymentListQuery>(
      (ref, query) => ref
          .watch(membershipTransactionRepositoryProvider)
          .payments(
            page: query.page,
            memberId: query.memberId,
            status: query.status,
            method: query.method,
            search: query.search,
            lifecycle: query.lifecycle,
          ),
    );

final membershipPaymentDetailProvider = FutureProvider.autoDispose
    .family<MembershipPaymentModel, int>(
      (ref, id) =>
          ref.watch(membershipTransactionRepositoryProvider).payment(id),
    );

final memberPaymentHistoryProvider = FutureProvider.autoDispose
    .family<PageResult<MembershipPaymentModel>, MemberTransactionHistoryQuery>(
      (ref, query) => ref
          .watch(membershipTransactionRepositoryProvider)
          .memberPayments(query.memberId, page: query.page),
    );

final cashierMembershipPackagesProvider = FutureProvider.autoDispose
    .family<PageResult<MembershipPackageModel>, CashierMembershipPackageQuery>(
      (ref, query) => ref
          .watch(membershipTransactionRepositoryProvider)
          .cashierMembershipPackages(page: query.page, search: query.search),
    );

class MembershipTransactionMutationState {
  const MembershipTransactionMutationState({this.busy = false, this.error});
  final bool busy;
  final Object? error;
}

final membershipTransactionMutationProvider =
    NotifierProvider.autoDispose<
      MembershipTransactionMutationController,
      MembershipTransactionMutationState
    >(MembershipTransactionMutationController.new);

class MembershipTransactionMutationController
    extends Notifier<MembershipTransactionMutationState> {
  @override
  MembershipTransactionMutationState build() =>
      const MembershipTransactionMutationState();

  Future<T> _run<T>(Future<T> Function() action) async {
    if (state.busy) {
      throw StateError('Operasi transaksi membership sedang diproses.');
    }
    final keepAlive = ref.keepAlive();
    state = const MembershipTransactionMutationState(busy: true);
    try {
      final result = await action();
      if (ref.mounted) state = const MembershipTransactionMutationState();
      return result;
    } catch (error) {
      if (ref.mounted) {
        state = MembershipTransactionMutationState(error: error);
      }
      rethrow;
    } finally {
      keepAlive.close();
    }
  }

  Future<MembershipModel> createMembership({
    required int memberId,
    required int packageId,
  }) async {
    final result = await _run(
      () => ref
          .read(membershipTransactionRepositoryProvider)
          .createMembership(memberId: memberId, packageId: packageId),
    );
    _invalidateMembership(result);
    return result;
  }

  Future<MembershipPaymentModel> createPayment({
    required int membershipId,
    required String method,
  }) async {
    final result = await _run(
      () => ref
          .read(membershipTransactionRepositoryProvider)
          .createPayment(membershipId: membershipId, method: method),
    );
    _invalidatePayment(result);
    ref.invalidate(membershipDetailProvider(membershipId));
    return result;
  }

  Future<MembershipPaymentModel> uploadProof(
    int paymentId, {
    required String filePath,
  }) async {
    final result = await _run(
      () => ref
          .read(membershipTransactionRepositoryProvider)
          .uploadProof(paymentId, filePath: filePath),
    );
    _invalidatePayment(result);
    return result;
  }

  Future<MembershipPaymentModel> confirmPayment(int paymentId) async {
    final result = await _run(
      () => ref
          .read(membershipTransactionRepositoryProvider)
          .confirmPayment(paymentId),
    );
    _invalidatePayment(result);
    return result;
  }

  Future<MembershipPaymentModel> cancelPayment(int paymentId) async {
    final result = await _run(
      () => ref
          .read(membershipTransactionRepositoryProvider)
          .cancelPayment(paymentId),
    );
    _invalidatePayment(result);
    return result;
  }

  void _invalidateMembership(MembershipModel result) {
    if (!ref.mounted) return;
    ref.invalidate(membershipListProvider);
    ref.invalidate(membershipDetailProvider(result.id));
    ref.invalidate(memberMembershipHistoryProvider);
  }

  void _invalidatePayment(MembershipPaymentModel result) {
    if (!ref.mounted) return;
    ref.invalidate(membershipPaymentListProvider);
    ref.invalidate(membershipPaymentDetailProvider(result.id));
    ref.invalidate(memberPaymentHistoryProvider);
    ref.invalidate(membershipListProvider);
    ref.invalidate(membershipDetailProvider(result.membershipId));
    ref.invalidate(memberMembershipHistoryProvider);
  }
}
