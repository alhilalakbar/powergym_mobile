import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_colors.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/status_badge.dart';
import 'package:powergym_mobile/features/opening_stock/data/models/opening_stock_models.dart';
import 'package:powergym_mobile/features/opening_stock/presentation/viewmodels/opening_stock_providers.dart';

class OpeningStocksPage extends ConsumerStatefulWidget {
  const OpeningStocksPage({super.key});
  @override
  ConsumerState<OpeningStocksPage> createState() => _OpeningStocksPageState();
}

class _OpeningStocksPageState extends ConsumerState<OpeningStocksPage> {
  final _search = TextEditingController();
  Timer? _debounce;
  int _page = 1;
  String _searchValue = '';
  String? _status;
  OpeningStockQuery get _query =>
      OpeningStockQuery(page: _page, search: _searchValue, status: _status);

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _searchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        _searchValue = value;
        _page = 1;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(openingStockListProvider(_query));
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(openingStockListProvider(_query)),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _search,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: 'Cari kode, catatan, pengguna, produk',
            ),
            onChanged: _searchChanged,
          ),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterChip('Semua', null),
                _filterChip('Draft', 'draft'),
                _filterChip('Posted', 'posted'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          async.when(
            loading: () => const LoadingState(),
            error: (error, _) => ErrorState(
              message: error is AppException
                  ? error.userMessage
                  : 'Stok awal tidak dapat dimuat.',
              onRetry: () => ref.invalidate(openingStockListProvider(_query)),
            ),
            data: _list,
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String? status) => Padding(
    padding: const EdgeInsets.only(right: AppSpacing.xs),
    child: ChoiceChip(
      label: Text(label),
      selected: _status == status,
      onSelected: (_) => setState(() {
        _status = status;
        _page = 1;
      }),
    ),
  );

  Widget _list(PageResult<OpeningStockModel> page) {
    if (page.items.isEmpty) {
      return EmptyState(
        message: _searchValue.trim().isEmpty
            ? 'Belum ada dokumen stok awal.'
            : 'Dokumen stok awal tidak ditemukan.',
      );
    }
    return Column(
      children: [
        ...page.items.map(_card),
        if (page.meta.lastPage > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Halaman ${page.meta.currentPage} dari ${page.meta.lastPage}',
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: page.meta.currentPage > 1
                        ? () => setState(() => _page--)
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    onPressed: page.meta.currentPage < page.meta.lastPage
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

  Widget _card(OpeningStockModel item) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.push('/opening-stock/${item.id}'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item.code,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                _statusBadge(item.status),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(formatMobileDate(item.date)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              item.userName?.isNotEmpty == true
                  ? item.userName!
                  : 'Pembuat tidak tersedia',
            ),
            const Divider(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: _metric('Jenis produk', '${item.details.length}'),
                ),
                Expanded(
                  child: _metric(
                    'Total nilai',
                    formatMobileCurrency(item.total),
                  ),
                ),
              ],
            ),
            if (item.note.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                item.note,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    ),
  );

  Widget _metric(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelSmall),
      const SizedBox(height: 2),
      Text(
        value,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    ],
  );
  Widget _statusBadge(String status) => StatusBadge(
    label: status == 'posted' ? 'Posted' : 'Draft',
    color: status == 'posted' ? AppColors.success : AppColors.warning,
  );
}
