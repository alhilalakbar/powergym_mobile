import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/status_badge.dart';
import 'package:powergym_mobile/features/member_status/data/models/member_status_models.dart';
import 'package:powergym_mobile/features/member_status/presentation/viewmodels/member_status_providers.dart';

class MemberStatusPage extends ConsumerWidget {
  const MemberStatusPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(memberStatusProvider);
    final controller = ref.read(memberStatusProvider.notifier);
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  state.busy ? Icons.contactless : Icons.nfc_outlined,
                  size: 64,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  state.scanning
                      ? 'Tempelkan kartu RFID ke belakang HP.'
                      : state.resolving
                      ? 'Memeriksa status member...'
                      : state.result == null
                      ? 'Tempelkan kartu RFID untuk memeriksa status membership.'
                      : 'Kartu berhasil diperiksa.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: state.busy ? null : controller.scan,
                  icon: state.busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.nfc),
                  label: Text(
                    state.scanning ? 'Menunggu kartu...' : 'Scan kartu RFID',
                  ),
                ),
                if (state.uid != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'UID: ${state.uid}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          if (state.error != null) ...[
            const SizedBox(height: AppSpacing.md),
            ErrorState(
              message: _errorMessage(state.error!),
              onRetry: state.busy ? null : controller.scan,
            ),
          ],
          if (state.result != null) ...[
            const SizedBox(height: AppSpacing.md),
            _ResultCard(result: state.result!),
          ],
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final MemberStatusModel result;

  @override
  Widget build(BuildContext context) {
    final membership = result.membership;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(result.name, style: Theme.of(context).textTheme.headlineSmall),
          Text(result.code),
          const Divider(height: AppSpacing.xl),
          _line('Status member', _statusLabel(result.memberStatus)),
          _line(
            'Kartu RFID',
            result.rfid.registered
                ? _statusLabel(result.rfid.status ?? 'Terdaftar')
                : 'Belum terdaftar',
          ),
          if (membership == null)
            if (result.lastMembership == null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: Text(_inactiveMembershipMessage(result)),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: Text(_inactiveMembershipMessage(result)),
              ),
              const SizedBox(height: AppSpacing.sm),
              _line(
                'Paket terakhir',
                result.lastMembership!.packageName ?? '-',
              ),
              _line(
                'Mulai terakhir',
                formatMobileDate(result.lastMembership!.startDate),
              ),
              _line(
                'Berakhir terakhir',
                formatMobileDate(result.lastMembership!.endDate),
              ),
              _line(
                'Status membership terakhir',
                _statusLabel(result.lastMembership!.status),
              ),
            ]
          else ...[
            const SizedBox(height: AppSpacing.md),
            _line('Paket', membership.packageName ?? '—'),
            _line('Mulai', formatMobileDate(membership.startDate)),
            _line('Berakhir', formatMobileDate(membership.endDate)),
            _line('Status membership', _statusLabel(membership.status)),
            _line(
              'Sisa masa berlaku',
              membership.remainingDays == null
                  ? '—'
                  : '${membership.remainingDays} hari',
            ),
            const SizedBox(height: AppSpacing.xs),
            StatusBadge(label: membership.status),
          ],
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => context.push(
              '/membership-transactions/member/${result.memberId}/history',
              extra: (name: result.name, code: result.code),
            ),
            icon: const Icon(Icons.history),
            label: const Text('Riwayat Membership'),
          ),
        ],
      ),
    );
  }

  String _inactiveMembershipMessage(MemberStatusModel result) {
    final last = result.lastMembership;
    if (last == null) return 'Member belum pernah memiliki membership.';
    if (last.status == 'pending' && last.paymentStatus == 'pending') {
      return 'Membership masih menunggu pembayaran.';
    }
    if (last.status == 'pending' && last.paymentStatus == 'dibatalkan') {
      return 'Pembayaran membership dibatalkan.';
    }
    if (last.status == 'kedaluwarsa') {
      return 'Membership sudah berakhir.';
    }
    return 'Status membership terakhir: ${_statusLabel(last.status)}';
  }

  Widget _line(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(value, textAlign: TextAlign.end)),
      ],
    ),
  );
}

String _statusLabel(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) return '-';

  return '${normalized[0].toUpperCase()}${normalized.substring(1)}';
}

String _errorMessage(Object error) => error is AppException
    ? error.userMessage
    : 'Kartu tidak dapat diperiksa. Silakan coba lagi.';
