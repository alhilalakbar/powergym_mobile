import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:powergym_mobile/widgets/transactions/transaction_summary_card.dart';
import 'package:powergym_mobile/widgets/transactions/transaction_card_header.dart';
import 'package:powergym_mobile/widgets/transactions/transaction_card_metadata.dart';
import 'package:powergym_mobile/widgets/transactions/transaction_card_metric.dart';
import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/theme/app_colors.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';
import 'package:powergym_mobile/features/purchasing/requests/data/models/purchase_request_models.dart';
import 'package:powergym_mobile/features/purchasing/requests/presentation/viewmodels/purchase_request_providers.dart';
import 'package:powergym_mobile/features/purchasing/requests/presentation/widgets/purchase_request_status.dart';

class PurchaseRequestsPage extends ConsumerStatefulWidget {
  const PurchaseRequestsPage({super.key});
  @override
  ConsumerState<PurchaseRequestsPage> createState() =>
      _PurchaseRequestsPageState();
}

class _PurchaseRequestsPageState extends ConsumerState<PurchaseRequestsPage> {
  final _search = TextEditingController();
  Timer? _debounce;
  int _page = 1;
  String _searchValue = '', _lifecycle = 'berjalan';
  String? _status;
  bool get _admin => ref.watch(authControllerProvider).user?.isAdmin == true;
  bool get _owner => ref.watch(authControllerProvider).user?.isOwner == true;
  PurchaseRequestQuery get _query => PurchaseRequestQuery(
    page: _page,
    search: _searchValue,
    status: _status,
    lifecycle: _lifecycle,
  );

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(purchaseRequestListProvider(_query));
    return RefreshIndicator(
      onRefresh: () async =>
          ref.invalidate(purchaseRequestListProvider(_query)),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _search,
            style: Theme.of(context).textTheme.bodyMedium,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surface,
              hintText: 'Cari kode permintaan',
              prefixIcon: const Icon(Icons.search, size: 20),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 14,
              ),
              border: _border(),
              enabledBorder: _border(),
              focusedBorder: _border(color: AppColors.primary),
            ),
            onChanged: _onSearch,
          ),
          const SizedBox(height: AppSpacing.sm),
          _lifecycleControl(),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String?>(
            initialValue: _status,
            decoration: InputDecoration(
              labelText: 'Status',
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: _border(),
              enabledBorder: _border(),
            ),
            items: const [
              DropdownMenuItem(value: null, child: Text('Semua status')),
              DropdownMenuItem(
                value: 'pending',
                child: Text('Menunggu Persetujuan'),
              ),
              DropdownMenuItem(value: 'disetujui', child: Text('Disetujui')),
              DropdownMenuItem(value: 'ditolak', child: Text('Ditolak')),
            ],
            onChanged: (value) => setState(() {
              _status = value;
              _page = 1;
            }),
          ),
          const SizedBox(height: AppSpacing.md),
          async.when(
            loading: () => const LoadingState(),
            error: (error, _) => ErrorState(
              message: error is AppException
                  ? error.userMessage
                  : 'Permintaan tidak dapat dimuat.',
              onRetry: () =>
                  ref.invalidate(purchaseRequestListProvider(_query)),
            ),
            data: _list,
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _border({Color color = AppColors.border}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: color),
      );

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        _searchValue = value.trim();
        _page = 1;
      });
    });
  }

  Widget _lifecycleControl() => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        for (final entry in const {
          'berjalan': 'Berjalan',
          'riwayat': 'Riwayat',
          'semua': 'Semua',
        }.entries)
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() {
                _lifecycle = entry.key;
                _page = 1;
              }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _lifecycle == entry.key
                      ? AppColors.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  entry.value,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _lifecycle == entry.key
                        ? Colors.black
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _list(PageResult<PurchaseRequestModel> result) {
    if (result.items.isEmpty) {
      return EmptyState(
        message: _searchValue.isEmpty
            ? 'Belum ada permintaan pembelian.'
            : 'Permintaan tidak ditemukan.',
      );
    }
    return Column(children: [...result.items.map(_card), _pagination(result)]);
  }

  Widget _card(PurchaseRequestModel request) {
    final requested = request.details.fold<int>(
      0,
      (sum, detail) => sum + detail.requested,
    );

    return TransactionSummaryCard(
      onTap: () => context.push('/purchase-requests/${request.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TransactionCardHeader(
            title: request.code,
            status: purchaseRequestStatusLabel(request.status),
            showChevron: false,
          ),

          const SizedBox(height: AppSpacing.sm),

          TransactionCardMetadata(
            icon: Icons.schedule_outlined,
            label: 'Tanggal',
            value: formatMobileDate(request.date),
          ),

          TransactionCardMetadata(
            icon: Icons.person_outline,
            label: 'Pemohon',
            value: request.applicant ?? '-',
          ),

          const SizedBox(height: AppSpacing.sm),

          Row(
            children: [
              Expanded(
                child: TransactionCardMetric(
                  label: 'Jenis produk',
                  value: '${request.details.length}',
                ),
              ),
              Expanded(
                child: TransactionCardMetric(
                  label: 'Diminta',
                  value: '$requested unit',
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),

          if (_admin && request.status == 'pending') ...[
            const Divider(height: AppSpacing.lg),
            _actions(request),
          ],
        ],
      ),
    );
  }

  Widget _actions(PurchaseRequestModel request) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (_admin && request.status == 'pending')
        IconButton(
          tooltip: 'Edit',
          onPressed: () async {
            final saved = await context.push(
              '/purchase-requests/${request.id}/edit',
              extra: request,
            );
            if (saved == true && mounted) {
              ref.invalidate(purchaseRequestListProvider);
            }
          },
          icon: const Icon(Icons.edit_outlined),
        ),
      if (_owner && request.status == 'pending')
        IconButton(
          tooltip: 'Keputusan',
          onPressed: () async {
            final saved = await context.push(
              '/purchase-requests/${request.id}/decision',
              extra: request,
            );
            if (saved == true && mounted) {
              ref.invalidate(purchaseRequestListProvider);
            }
          },
          icon: const Icon(Icons.gavel_outlined),
        ),
    ],
  );
  
  Widget _pagination(PageResult<PurchaseRequestModel> result) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Flexible(
        child: Text(
          'Halaman ${result.meta.currentPage} dari ${result.meta.lastPage}',
        ),
      ),
      Row(
        children: [
          IconButton(
            tooltip: 'Halaman sebelumnya',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: _page > 1 ? () => setState(() => _page--) : null,
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            tooltip: 'Halaman berikutnya',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: _page < result.meta.lastPage
                ? () => setState(() => _page++)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    ],
  );
}
