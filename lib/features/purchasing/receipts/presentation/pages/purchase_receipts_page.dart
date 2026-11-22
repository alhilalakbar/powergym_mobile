import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';
import 'package:powergym_mobile/features/purchasing/receipts/data/models/purchase_receipt_models.dart';
import 'package:powergym_mobile/features/purchasing/receipts/presentation/viewmodels/purchase_receipt_providers.dart';

class PurchaseReceiptsPage extends ConsumerStatefulWidget {
  const PurchaseReceiptsPage({super.key});

  @override
  ConsumerState<PurchaseReceiptsPage> createState() =>
      _PurchaseReceiptsPageState();
}

class _PurchaseReceiptsPageState extends ConsumerState<PurchaseReceiptsPage> {
  final _search = TextEditingController();

  Timer? _debounce;
  int _page = 1;
  String _value = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = PurchaseReceiptQuery(
      page: _page,
      search: _value,
    );

    final async = ref.watch(purchaseReceiptListProvider(query));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(purchaseReceiptListProvider(query));
      },
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          TextField(
            controller: _search,
            decoration: const InputDecoration(
              labelText: 'Cari kode penerimaan',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: _onSearch,
          ),
          const SizedBox(height: AppSpacing.md),
          async.when(
            loading: () => const LoadingState(),
            error: (error, _) => ErrorState(
              message: error is AppException
                  ? error.userMessage
                  : 'Riwayat penerimaan tidak dapat dimuat.',
              onRetry: () {
                ref.invalidate(purchaseReceiptListProvider(query));
              },
            ),
            data: _list,
          ),
        ],
      ),
    );
  }

  void _onSearch(String value) {
    _debounce?.cancel();

    _debounce = Timer(
      const Duration(milliseconds: 350),
      () {
        if (!mounted) return;

        setState(() {
          _value = value.trim();
          _page = 1;
        });
      },
    );
  }

  Widget _list(PageResult<PurchaseReceiptModel> result) {
    if (result.items.isEmpty) {
      return EmptyState(
        message: _value.isEmpty
            ? 'Belum ada riwayat penerimaan.'
            : 'Penerimaan tidak ditemukan.',
      );
    }

    return Column(
      children: [
        for (final receipt in result.items)
          Padding(
            padding: const EdgeInsets.only(
              bottom: AppSpacing.sm,
            ),
            child: AppCard(
              child: InkWell(
                onTap: () {
                  context.push('/purchase-receipts/${receipt.id}');
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MobileCardHeader(
                      title: receipt.code,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    MobileMetaRow(
                      label: 'Tanggal',
                      value: formatMobileDate(receipt.date),
                    ),
                    MobileMetaRow(
                      label: 'Pembelian',
                      value: receipt.purchaseCode,
                    ),
                    MobileMetaRow(
                      label: 'Supplier',
                      value: receipt.supplier,
                    ),
                    MobileMetaRow(
                      label: 'Penerima',
                      value: receipt.receiverName,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Expanded(
                          child: MobileMetricPair(
                            label: 'Jenis produk',
                            value: formatMobileQuantity(
                              receipt.productTypeCount,
                            ),
                          ),
                        ),
                        Expanded(
                          child: MobileMetricPair(
                            label: 'Total diterima',
                            value:
                                '${formatMobileQuantity(receipt.totalQuantity)} unit',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Halaman ${result.meta.currentPage} '
              'dari ${result.meta.lastPage}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Halaman sebelumnya',
                  onPressed: _page > 1
                      ? () => setState(() => _page--)
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  tooltip: 'Halaman berikutnya',
                  onPressed: _page < result.meta.lastPage
                      ? () => setState(() => _page++)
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
}
