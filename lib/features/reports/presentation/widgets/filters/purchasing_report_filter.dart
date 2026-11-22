import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/filters/report_search_filter.dart';
import 'package:powergym_mobile/features/suppliers/data/queries/supplier_query.dart';
import 'package:powergym_mobile/features/suppliers/presentation/viewmodels/supplier_providers.dart';

class PurchasingReportFilter extends ConsumerStatefulWidget {
  const PurchasingReportFilter({
    required this.receiptStatus,
    required this.paymentStatus,
    required this.purchaseStatus,
    required this.supplierId,
    required this.onChanged,
    required this.onSupplierChanged,
    super.key,
  });
  final String? receiptStatus, paymentStatus, purchaseStatus;
  final int? supplierId;
  final void Function(String?, String?, String?, String) onChanged;
  final ValueChanged<int?> onSupplierChanged;
  @override
  ConsumerState<PurchasingReportFilter> createState() =>
      _PurchasingReportFilterState();
}

class _PurchasingReportFilterState
    extends ConsumerState<PurchasingReportFilter> {
  String search = '';

  @override
  Widget build(BuildContext context) {
    final suppliers = ref.watch(
      supplierListProvider(const SupplierQuery(status: 'aktif')),
    );
    return Column(
      children: [
        ReportSearchFilter(
          onChanged: (value) {
            search = value;
            widget.onChanged(
              widget.receiptStatus,
              widget.paymentStatus,
              widget.purchaseStatus,
              search,
            );
          },
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final fields = [
              _select(
                'Penerimaan',
                widget.receiptStatus,
                {
                  'belum_diterima': 'Belum Diterima',
                  'diterima_sebagian': 'Diterima Sebagian',
                  'selesai_diterima': 'Selesai Diterima',
                },
                (value) => widget.onChanged(
                  value,
                  widget.paymentStatus,
                  widget.purchaseStatus,
                  search,
                ),
              ),
              _select(
                'Pembayaran',
                widget.paymentStatus,
                {'belum_lunas': 'Belum Lunas', 'lunas': 'Lunas'},
                (value) => widget.onChanged(
                  widget.receiptStatus,
                  value,
                  widget.purchaseStatus,
                  search,
                ),
              ),
            ];
            if (constraints.maxWidth < 420) {
              return Column(
                children: [
                  fields[0],
                  const SizedBox(height: AppSpacing.sm),
                  fields[1],
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: fields[0]),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: fields[1]),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        _select(
          'Status pembelian',
          widget.purchaseStatus,
          {'draft': 'Draf', 'dipesan': 'Dipesan', 'dibatalkan': 'Dibatalkan'},
          (value) => widget.onChanged(
            widget.receiptStatus,
            widget.paymentStatus,
            value,
            search,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        suppliers.when(
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => const SizedBox.shrink(),
          data: (result) => DropdownButtonFormField<int?>(
            initialValue: widget.supplierId,
            decoration: const InputDecoration(labelText: 'Pemasok'),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('Semua pemasok'),
              ),
              ...result.items.map(
                (item) => DropdownMenuItem<int?>(
                  value: item.id,
                  child: Text(item.name),
                ),
              ),
            ],
            onChanged: widget.onSupplierChanged,
          ),
        ),
      ],
    );
  }

  Widget _select(
    String label,
    String? value,
    Map<String, String> items,
    ValueChanged<String?> onChanged,
  ) => DropdownButtonFormField<String?>(
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: [
      const DropdownMenuItem<String?>(value: null, child: Text('Semua')),
      ...items.entries.map(
        (entry) => DropdownMenuItem(value: entry.key, child: Text(entry.value)),
      ),
    ],
    onChanged: onChanged,
  );
}
