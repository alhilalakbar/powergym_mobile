import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/features/rfid_management/data/models/rfid_management_models.dart';
import 'package:powergym_mobile/features/rfid_management/data/repositories/rfid_management_repository.dart';

final rfidManagementRepositoryProvider = Provider<RfidManagementRepository>(
  (ref) => RfidManagementRepository(ref.watch(apiClientProvider)),
);

class RfidCardsQuery {
  const RfidCardsQuery({required this.memberId, this.page = 1});
  final int memberId;
  final int page;
  @override
  bool operator ==(Object other) =>
      other is RfidCardsQuery &&
      other.memberId == memberId &&
      other.page == page;
  @override
  int get hashCode => Object.hash(memberId, page);
}

final rfidCardsProvider = FutureProvider.autoDispose
    .family<RfidCardListResult, RfidCardsQuery>(
      (ref, query) => ref
          .watch(rfidManagementRepositoryProvider)
          .cards(query.memberId, page: query.page),
    );

class GlobalRfidCardsQuery {
  const GlobalRfidCardsQuery({
    this.page = 1,
    this.search = '',
    this.status = 'all',
  });
  final int page;
  final String search;
  final String status;
  @override
  bool operator ==(Object other) =>
      other is GlobalRfidCardsQuery &&
      other.page == page &&
      other.search == search &&
      other.status == status;
  @override
  int get hashCode => Object.hash(page, search, status);
}

final globalRfidCardsProvider = FutureProvider.autoDispose
    .family<RfidCardListResult, GlobalRfidCardsQuery>(
      (ref, query) => ref
          .watch(rfidManagementRepositoryProvider)
          .allCards(
            page: query.page,
            search: query.search,
            status: query.status,
          ),
    );

class RfidMutationState {
  const RfidMutationState({this.busy = false, this.error, this.success});
  final bool busy;
  final Object? error;
  final String? success;
}

final rfidMutationProvider =
    NotifierProvider.autoDispose<RfidMutationController, RfidMutationState>(
      RfidMutationController.new,
    );

class RfidMutationController extends Notifier<RfidMutationState> {
  @override
  RfidMutationState build() => const RfidMutationState();

  Future<RfidCardModel?> save({
    required int memberId,
    required String uid,
  }) async {
    final value = uid.trim();
    if (state.busy) return null;
    if (value.isEmpty) {
      state = const RfidMutationState(
        error: FormatException('UID RFID wajib diisi.'),
      );
      return null;
    }
    state = const RfidMutationState(busy: true);
    try {
      final card = await ref
          .read(rfidManagementRepositoryProvider)
          .registerOrReplace(memberId, value);
      if (ref.mounted) {
        ref.invalidate(rfidCardsProvider);
        state = const RfidMutationState(
          success: 'Kartu RFID berhasil disimpan.',
        );
      }
      return card;
    } catch (error) {
      if (ref.mounted) state = RfidMutationState(error: error);
      return null;
    }
  }
}
