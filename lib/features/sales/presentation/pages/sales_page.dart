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
import 'package:powergym_mobile/features/sales/data/models/sales_models.dart';
import 'package:powergym_mobile/features/sales/presentation/viewmodels/sales_providers.dart';

class SalesPage extends ConsumerStatefulWidget {
  const SalesPage({super.key});
  @override
  ConsumerState<SalesPage> createState() => _SalesPageState();
}

String _message(Object error) => error is AppException
    ? error.userMessage
    : 'Operasi penjualan tidak dapat diselesaikan.';

class _SalesPageState extends ConsumerState<SalesPage> {
  int page = 1;
  String? status, method;
  String search = '';
  @override
  Widget build(BuildContext context) {
    final query = SalesListQuery(
      page: page,
      status: status,
      method: method,
      search: search.isEmpty ? null : search,
    );
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(salesListProvider(query)),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            const SizedBox(height: AppSpacing.sm),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Cari kode penjualan',
                prefixIcon: Icon(Icons.search),
              ),
              onSubmitted: (value) => setState(() {
                search = value.trim();
                page = 1;
              }),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _filter(
                    'Status',
                    status,
                    {
                      'pending': 'Pending',
                      'berhasil': 'Berhasil',
                      'dibatalkan': 'Dibatalkan',
                    },
                    (v) => setState(() {
                      status = v;
                      page = 1;
                    }),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _filter(
                    'Metode',
                    method,
                    {'tunai': 'Tunai', 'qris': 'QRIS'},
                    (v) => setState(() {
                      method = v;
                      page = 1;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ref
                .watch(salesListProvider(query))
                .when(
                  loading: () => const LoadingState(),
                  error: (e, _) => ErrorState(
                    message: _message(e),
                    onRetry: () => ref.invalidate(salesListProvider(query)),
                  ),
                  data: (result) => _list(result),
                ),
          ],
        ),
      ),
    );
  }

  Widget _filter(
    String label,
    String? value,
    Map<String, String> items,
    ValueChanged<String?> onChanged,
  ) => DropdownButtonFormField<String?>(
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      const DropdownMenuItem(value: null, child: Text('Semua')),
      ...items.entries.map(
        (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
      ),
    ],
    onChanged: onChanged,
  );
  Widget _list(PageResult<SaleModel> result) => result.items.isEmpty
      ? const EmptyState(message: 'Belum ada transaksi penjualan.')
      : Column(
          children: [
            for (final sale in result.items)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  child: InkWell(
                    onTap: () => context.push('/sales/${sale.id}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MobileCardHeader(title: sale.code, status: sale.status),
                        const SizedBox(height: AppSpacing.sm),
                        MobileMetaRow(
                          label: 'Tanggal',
                          value: formatMobileDate(sale.saleDate),
                        ),
                        MobileMetaRow(
                          label: 'Metode',
                          value: sale.method.toUpperCase(),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        MobileMetricPair(
                          label: 'Total',
                          value: formatMobileCurrency(sale.total),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  'Halaman ${result.meta.currentPage} dari ${result.meta.lastPage}',
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: page > 1 ? () => setState(() => page--) : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    IconButton(
                      onPressed: page < result.meta.lastPage
                          ? () => setState(() => page++)
                          : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
}
