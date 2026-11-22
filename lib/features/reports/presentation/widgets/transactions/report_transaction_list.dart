import 'package:flutter/material.dart';

import 'package:powergym_mobile/features/reports/data/models/report_models.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/transactions/report_transaction_card.dart';

class ReportTransactionList extends StatelessWidget {
  const ReportTransactionList({
    required this.result,
    required this.emptyMessage,
    required this.statusFilter,
    required this.onStatusChanged,
    required this.exportActions,
    required this.onTransactionTap,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final PageResult<ReportTransaction> result;
  final String emptyMessage;
  final String statusFilter;
  final ValueChanged<String> onStatusChanged;
  final Widget exportActions;
  final ValueChanged<ReportTransaction> onTransactionTap;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _statusSelector(),
      Align(alignment: Alignment.centerRight, child: exportActions),
      if (result.items.isEmpty)
        EmptyState(message: emptyMessage)
      else
        ...result.items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ReportTransactionCard(
              item: item,
              onTap: () => onTransactionTap(item),
            ),
          ),
        ),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: result.meta.currentPage > 1 ? onPrevious : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Text('${result.meta.currentPage} / ${result.meta.lastPage}'),
          IconButton(
            onPressed: result.meta.currentPage < result.meta.lastPage
                ? onNext
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    ],
  );

  Widget _statusSelector() => DropdownButtonFormField<String>(
    initialValue: statusFilter,
    decoration: const InputDecoration(labelText: 'Status transaksi'),
    items: const [
      DropdownMenuItem(value: 'semua', child: Text('Semua')),
      DropdownMenuItem(value: 'pending', child: Text('Menunggu')),
      DropdownMenuItem(value: 'berhasil', child: Text('Berhasil')),
      DropdownMenuItem(value: 'dibatalkan', child: Text('Dibatalkan')),
    ],
    onChanged: (value) {
      if (value != null) onStatusChanged(value);
    },
  );
}
