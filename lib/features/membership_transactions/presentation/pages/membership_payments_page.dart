import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';
import 'package:powergym_mobile/features/membership_transactions/data/models/membership_transaction_models.dart';
import 'package:powergym_mobile/features/membership_transactions/presentation/viewmodels/membership_transaction_providers.dart';

class MembershipPaymentsPage extends ConsumerStatefulWidget {
  const MembershipPaymentsPage({super.key});

  @override
  ConsumerState<MembershipPaymentsPage> createState() =>
      _MembershipPaymentsPageState();
}

class _MembershipPaymentsPageState
    extends ConsumerState<MembershipPaymentsPage> {
  final searchController = TextEditingController();
  Timer? debounce;
  int page = 1;
  String? status;
  String? method;
  String lifecycle = 'semua';
  String search = '';

  MembershipPaymentListQuery get query => MembershipPaymentListQuery(
    page: page,
    status: status,
    method: method,
    search: search.isEmpty ? null : search,
    lifecycle: lifecycle,
  );

  @override
  void dispose() {
    debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(membershipPaymentListProvider(query));
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/membership-transactions/new'),
        icon: const Icon(Icons.add_card),
        label: const Text('Buat Transaksi'),
      ),
      body: RefreshIndicator(
        onRefresh: () async =>
            ref.invalidate(membershipPaymentListProvider(query)),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                labelText: 'Cari kode pembayaran atau member',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                debounce?.cancel();
                debounce = Timer(const Duration(milliseconds: 350), () {
                  if (!mounted) return;
                  setState(() {
                    search = value.trim();
                    page = 1;
                  });
                });
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                _select<String?>(
                  label: 'Lifecycle',
                  value: lifecycle,
                  items: const {
                    'berjalan': 'Berjalan',
                    'riwayat': 'Riwayat',
                    'semua': 'Semua',
                  },
                  onChanged: (value) => setState(() {
                    lifecycle = value!;
                    page = 1;
                  }),
                ),
                _select<String?>(
                  label: 'Status',
                  value: status,
                  items: const {
                    'pending': 'Pending',
                    'berhasil': 'Berhasil',
                    'dibatalkan': 'Dibatalkan',
                  },
                  onChanged: (value) => setState(() {
                    status = value;
                    page = 1;
                  }),
                ),
                _select<String?>(
                  label: 'Metode',
                  value: method,
                  items: const {'tunai': 'Tunai', 'qris': 'QRIS'},
                  onChanged: (value) => setState(() {
                    method = value;
                    page = 1;
                  }),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            async.when(
              loading: () => const LoadingState(),
              error: (error, _) => ErrorState(
                message: _message(error, 'Pembayaran tidak dapat dimuat.'),
                onRetry: () =>
                    ref.invalidate(membershipPaymentListProvider(query)),
              ),
              data: _content,
            ),
          ],
        ),
      ),
    );
  }

  Widget _select<T>({
    required String label,
    required String? value,
    required Map<String, String> items,
    required ValueChanged<String?> onChanged,
  }) => SizedBox(
    width: 150,
    child: DropdownButtonFormField<String?>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem<String?>(value: null, child: Text('Semua')),
        ...items.entries.map(
          (entry) =>
              DropdownMenuItem(value: entry.key, child: Text(entry.value)),
        ),
      ],
      onChanged: onChanged,
    ),
  );

  Widget _content(PageResult<MembershipPaymentModel> result) {
    if (result.items.isEmpty) {
      return const EmptyState(message: 'Belum ada pembayaran membership.');
    }
    return Column(
      children: [
        for (final item in result.items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              child: InkWell(
                onTap: () => context.push('/membership-payments/${item.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MobileCardHeader(
                      title: item.code,
                      status: item.status ?? '-',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    MobileMetaRow(
                      label: 'Member',
                      value:
                          item.membership?.member?.name ??
                          'Member #${item.membershipId}',
                    ),
                    MobileMetaRow(
                      label: 'Metode',
                      value: item.method.toUpperCase(),
                    ),
                    MobileMetaRow(
                      label: 'Tanggal',
                      value: formatMobileDate(item.paymentDate),
                    ),
                    MobileMetricPair(
                      label: 'Nominal',
                      value: formatMobileCurrency(item.amount),
                    ),
                  ],
                ),
              ),
            ),
          ),
        _pager(result.meta),
      ],
    );
  }

  Widget _pager(PaginationMeta meta) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    children: [
      Text('Halaman ${meta.currentPage} dari ${meta.lastPage}'),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: page > 1 ? () => setState(() => page--) : null,
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            onPressed: page < meta.lastPage
                ? () => setState(() => page++)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    ],
  );
}

String _message(Object error, String fallback) =>
    error is AppException ? error.userMessage : fallback;
