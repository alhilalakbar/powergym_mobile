import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/status_badge.dart';
import 'package:powergym_mobile/features/member_checkin/presentation/viewmodels/member_checkin_providers.dart';

class MemberCheckinPage extends ConsumerWidget {
  const MemberCheckinPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(memberCheckinProvider);
    final controller = ref.read(memberCheckinProvider.notifier);
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  state.scanning ? Icons.contactless : Icons.nfc_outlined,
                  size: 64,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  state.scanning
                      ? 'Tempelkan kartu RFID ke belakang HP.'
                       : 'Scan kartu RFID untuk validasi dan check-in otomatis.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed:
                      state.scanning || state.previewBusy || state.checkinBusy
                      ? null
                      : controller.scan,
                  icon: state.scanning
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.nfc),
                  label: Text(
                    state.scanning ? 'Menunggu kartu...' : 'Scan kartu RFID',
                  ),
                ),
              ],
            ),
          ),
          if (state.error != null) ...[
            const SizedBox(height: AppSpacing.md),
            _Error(error: state.error!),
          ],
          if (state.preview != null) ...[
            const SizedBox(height: AppSpacing.md),
            _Preview(state: state),
          ],
          if (state.result != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Text(
                'Check-in berhasil: ${state.result!.code}\nWaktu: ${formatMobileDate(state.result!.checkedInAt)}',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.state});
  final MemberCheckinState state;
  @override
  Widget build(BuildContext context) {
    final item = state.preview!;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.member.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              StatusBadge(
                label: item.eligible
                    ? 'Siap check-in'
                    : 'Tidak memenuhi syarat',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Kode member: ${item.member.code}'),
          Text('UID: ${item.card.uid}'),
          Text('Status kartu: ${item.card.status}'),
          Text('Status membership: ${item.membership.status}'),
          Text(
            'Masa aktif: ${formatMobileDate(item.membership.startDate)} s/d ${formatMobileDate(item.membership.endDate)}',
          ),
          if (item.lastCheckin != null)
            Text('Check-in terakhir: ${formatMobileDate(item.lastCheckin)}'),
          const SizedBox(height: AppSpacing.md),
          if (state.checkinBusy)
            const LinearProgressIndicator()
          else if (state.result == null && item.eligible)
            const Text(
              'Membership valid. Check-in sedang dicatat otomatis.',
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error({required this.error});
  final Object error;
  @override
  Widget build(BuildContext context) {
    final reason = checkinReason(error);
    final message = switch (reason) {
      'uid_not_found' => 'Kartu RFID tidak dikenal.',
      'card_inactive' => 'Kartu RFID tidak aktif.',
      'member_inactive' => 'Member tidak aktif.',
      'membership_ineligible' => 'Membership tidak memenuhi syarat.',
      'checkin_cooldown' =>
        'Member baru saja check-in. Tunggu interval berikutnya.',
      _ => _errorMessage(error),
    };
    return ErrorState(message: message);
  }
}

String _errorMessage(Object error) =>
    error is AppException ? error.userMessage : 'Check-in gagal.';
