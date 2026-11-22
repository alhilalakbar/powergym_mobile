import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/core/nfc/nfc_reader.dart';
import 'package:powergym_mobile/features/member_checkin/data/models/member_checkin_models.dart';
import 'package:powergym_mobile/features/member_checkin/data/repositories/member_checkin_repository.dart';

final memberCheckinRepositoryProvider = Provider<MemberCheckinRepository>(
  (ref) => MemberCheckinRepository(ref.watch(apiClientProvider)),
);

class MemberCheckinHistoryQuery {
  const MemberCheckinHistoryQuery({
    this.page = 1,
    this.memberId,
    this.uid,
    this.dateFrom,
    this.dateTo,
  });
  final int page;
  final int? memberId;
  final String? uid;
  final String? dateFrom;
  final String? dateTo;
  @override
  bool operator ==(Object other) =>
      other is MemberCheckinHistoryQuery &&
      other.page == page &&
      other.memberId == memberId &&
      other.uid == uid &&
      other.dateFrom == dateFrom &&
      other.dateTo == dateTo;
  @override
  int get hashCode => Object.hash(page, memberId, uid, dateFrom, dateTo);
}

final memberCheckinHistoryProvider = FutureProvider.autoDispose
    .family<MemberCheckinHistoryResult, MemberCheckinHistoryQuery>(
      (ref, query) => ref
          .watch(memberCheckinRepositoryProvider)
          .history(
            page: query.page,
            memberId: query.memberId,
            uid: query.uid,
            dateFrom: query.dateFrom,
            dateTo: query.dateTo,
          ),
    );

class MemberCheckinState {
  const MemberCheckinState({
    this.uid = '',
    this.preview,
    this.result,
    this.error,
    this.scanning = false,
    this.previewBusy = false,
    this.checkinBusy = false,
  });
  final String uid;
  final MemberCheckinPreviewModel? preview;
  final MemberCheckinModel? result;
  final Object? error;
  final bool scanning;
  final bool previewBusy;
  final bool checkinBusy;
  bool get canCheckin =>
      !scanning &&
      !previewBusy &&
      !checkinBusy &&
      preview?.eligible == true &&
      preview?.card.uid == uid;
  MemberCheckinState copyWith({
    String? uid,
    MemberCheckinPreviewModel? preview,
    MemberCheckinModel? result,
    Object? error = _unset,
    bool? scanning,
    bool? previewBusy,
    bool? checkinBusy,
    bool clearPreview = false,
    bool clearResult = false,
  }) => MemberCheckinState(
    uid: uid ?? this.uid,
    preview: clearPreview ? null : (preview ?? this.preview),
    result: clearResult ? null : (result ?? this.result),
    error: identical(error, _unset) ? this.error : error,
    scanning: scanning ?? this.scanning,
    previewBusy: previewBusy ?? this.previewBusy,
    checkinBusy: checkinBusy ?? this.checkinBusy,
  );
}

const _unset = Object();

final memberCheckinProvider =
    NotifierProvider.autoDispose<MemberCheckinController, MemberCheckinState>(
      MemberCheckinController.new,
    );

class MemberCheckinController extends Notifier<MemberCheckinState> {
  @override
  MemberCheckinState build() => const MemberCheckinState();

  void setUid(String value) => state = state.copyWith(
    uid: value.trim(),
    clearPreview: true,
    clearResult: true,
    error: null,
  );

  Future<void> scan() async {
    if (state.scanning || state.previewBusy || state.checkinBusy) return;
    state = state.copyWith(
      scanning: true,
      error: null,
      clearPreview: true,
      clearResult: true,
    );
    try {
      final result = await ref.read(nfcReaderProvider).scan();
      if (ref.mounted) {
        state = state.copyWith(scanning: false, uid: result.normalizedUid);
        await preview();
      }
    } catch (error) {
      if (ref.mounted) state = state.copyWith(scanning: false, error: error);
    }
  }

  Future<void> preview() async {
    final uid = state.uid.trim();
    if (uid.isEmpty || state.previewBusy || state.checkinBusy || state.scanning)
      return;
    state = state.copyWith(previewBusy: true, error: null, clearResult: true);
    try {
      final result = await ref
          .read(memberCheckinRepositoryProvider)
          .preview(uid);
      if (ref.mounted && state.uid == uid)
        state = state.copyWith(preview: result, previewBusy: false);
      // Desktop performs check-in immediately after successful eligibility
      // preview. Keep the backend validation sequence without a second UI
      // confirmation action.
      await checkin();
    } catch (error) {
      if (ref.mounted)
        state = state.copyWith(
          uid: '',
          previewBusy: false,
          error: error,
          clearPreview: true,
        );
    }
  }

  Future<void> checkin() async {
    final uid = state.uid.trim();
    if (!state.canCheckin) return;
    state = state.copyWith(checkinBusy: true, error: null);
    try {
      final result = await ref
          .read(memberCheckinRepositoryProvider)
          .checkin(uid);
      if (ref.mounted && state.uid == uid)
        state = state.copyWith(checkinBusy: false, result: result);
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(
          uid: '',
          checkinBusy: false,
          error: error,
          clearPreview: true,
        );
      }
    }
  }
}

final nfcReaderProvider = Provider((ref) => NfcReader());

String? checkinReason(Object? error) =>
    error is AppException && error.errors is Map
    ? (error.errors as Map)['reason']?.toString()
    : null;
