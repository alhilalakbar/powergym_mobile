import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';
import 'package:powergym_mobile/features/visits/data/models/visit_models.dart';
import 'package:powergym_mobile/features/visits/presentation/viewmodels/visit_providers.dart';

class VisitsPage extends ConsumerStatefulWidget {
  const VisitsPage({super.key});
  @override
  ConsumerState<VisitsPage> createState() => _VisitsPageState();
}

class _VisitsPageState extends ConsumerState<VisitsPage> {
  int page = 1;
  String? status, method;
  String search = '';

  @override
  Widget build(BuildContext context) {
    final query = VisitQuery(
      page: page,
      status: status,
      method: method,
      search: search.isEmpty ? null : search,
    );
    final busy = ref.watch(visitMutationProvider).busy;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: busy ? null : () => _create(context),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Catat Kunjungan'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(visitsProvider(query)),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Cari kode kunjungan',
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
                    (value) => setState(() {
                      status = value;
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
                    (value) => setState(() {
                      method = value;
                      page = 1;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ref
                .watch(visitsProvider(query))
                .when(
                  loading: () => const LoadingState(),
                  error: (error, _) => ErrorState(
                    message: _message(error),
                    onRetry: () => ref.invalidate(visitsProvider(query)),
                  ),
                  data: _list,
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

  Widget _list(VisitListResult result) {
    if (result.items.isEmpty)
      return const EmptyState(message: 'Belum ada kunjungan non-member.');
    return Column(
      children: [
        for (final item in result.items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              child: InkWell(
                onTap: () => context.push('/visits/${item.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MobileCardHeader(title: item.code, status: item.status),
                    const SizedBox(height: AppSpacing.sm),
                    MobileMetaRow(
                      label: 'Tanggal',
                      value: formatMobileDate(item.visitedAt),
                    ),
                    MobileMetaRow(
                      label: 'Metode',
                      value: item.method.toUpperCase(),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    MobileMetricPair(
                      label: 'Biaya',
                      value: formatMobileCurrency(item.fee),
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

  Future<void> _create(BuildContext context) async {
    final method = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Tunai'),
              onTap: () => Navigator.pop(context, 'tunai'),
            ),
            ListTile(
              title: const Text('QRIS'),
              onTap: () => Navigator.pop(context, 'qris'),
            ),
          ],
        ),
      ),
    );
    if (method == null || !mounted) return;
    final result = await ref
        .read(visitMutationProvider.notifier)
        .run(() => ref.read(visitRepositoryProvider).create(method));
    if (result != null && mounted) context.go('/visits/${result.id}');
  }
}

String _message(Object error) => error is AppException
    ? error.userMessage
    : 'Operasi kunjungan tidak dapat diselesaikan.';
