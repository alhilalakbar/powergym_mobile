import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/features/member_checkin/presentation/viewmodels/member_checkin_providers.dart'
    show nfcReaderProvider;
import 'package:powergym_mobile/features/member_status/data/models/member_status_models.dart';
import 'package:powergym_mobile/features/member_status/data/repositories/member_status_repository.dart';

final memberStatusRepositoryProvider = Provider<MemberStatusRepository>(
  (ref) => MemberStatusRepository(ref.watch(apiClientProvider)),
);

class MemberStatusState {
  const MemberStatusState({
    this.uid,
    this.result,
    this.error,
    this.scanning = false,
    this.resolving = false,
  });

  final String? uid;
  final MemberStatusModel? result;
  final Object? error;
  final bool scanning;
  final bool resolving;

  bool get busy => scanning || resolving;

  MemberStatusState copyWith({
    String? uid,
    MemberStatusModel? result,
    Object? error = _unset,
    bool? scanning,
    bool? resolving,
    bool clearResult = false,
  }) => MemberStatusState(
    uid: uid ?? this.uid,
    result: clearResult ? null : (result ?? this.result),
    error: identical(error, _unset) ? this.error : error,
    scanning: scanning ?? this.scanning,
    resolving: resolving ?? this.resolving,
  );
}

const _unset = Object();

final memberStatusProvider =
    NotifierProvider.autoDispose<MemberStatusController, MemberStatusState>(
      MemberStatusController.new,
    );

class MemberStatusController extends Notifier<MemberStatusState> {
  @override
  MemberStatusState build() => const MemberStatusState();

  Future<void> scan() async {
    if (state.busy) return;
    state = state.copyWith(
      scanning: true,
      error: null,
      clearResult: true,
    );
    try {
      // Reuse the existing NFC lifecycle, UID conversion, poll timeout, and
      // finish() handling used by check-in and RFID management.
      final scan = await ref.read(nfcReaderProvider).scan();
      if (!ref.mounted) return;
      state = state.copyWith(
        uid: scan.normalizedUid,
        scanning: false,
        resolving: true,
      );
      final result = await ref
          .read(memberStatusRepositoryProvider)
          .resolve(scan.normalizedUid);
      if (ref.mounted) {
        state = state.copyWith(result: result, resolving: false);
      }
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(
          scanning: false,
          resolving: false,
          error: error,
          clearResult: true,
        );
      }
    }
  }

  void reset() => state = const MemberStatusState();
}
