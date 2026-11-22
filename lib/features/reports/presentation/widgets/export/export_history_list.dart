import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/features/reports/presentation/formatters/report_value_formatter.dart';
import 'package:powergym_mobile/features/reports/presentation/viewmodels/report_providers.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';

class ExportHistoryList extends ConsumerWidget {
  const ExportHistoryList({
    required this.page,
    required this.onPageChanged,
    super.key,
  });
  final int page;
  final ValueChanged<int> onPageChanged;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(exportHistoryProvider(page))
      .when(
        loading: () => const LoadingState(),
        error: (error, _) => ErrorState(
          message: 'Gagal memuat riwayat ekspor: $error',
          onRetry: () => ref.invalidate(exportHistoryProvider(page)),
        ),
        data: (result) => result.items.isEmpty
            ? const EmptyState(message: 'Belum ada riwayat ekspor.')
            : Column(
                children: [
                  ...result.items.map(
                    (item) => AppCard(
                      child: ListTile(
                        title: Text(
                          '${item.format.toUpperCase()} · ${reportModuleLabel(item.module)}',
                        ),
                        subtitle: Text(
                          '${formatMobileDateTime(item.exportedAt)}\n'
                          '${item.owner} · ${reportModuleLabel(item.category)}\n'
                          '${item.periodStart == null ? 'Semua waktu' : formatMobileDate(item.periodStart)} - '
                          '${item.periodEnd == null ? 'Sekarang' : formatMobileDate(item.periodEnd)}',
                        ),
                        isThreeLine: true,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: result.meta.currentPage > 1
                            ? () => onPageChanged(page - 1)
                            : null,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Text(
                        '${result.meta.currentPage} / ${result.meta.lastPage}',
                      ),
                      IconButton(
                        onPressed:
                            result.meta.currentPage < result.meta.lastPage
                            ? () => onPageChanged(page + 1)
                            : null,
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ],
              ),
      );
}
