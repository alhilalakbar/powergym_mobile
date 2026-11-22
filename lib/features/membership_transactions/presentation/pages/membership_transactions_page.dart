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

class MembershipTransactionsPage extends ConsumerStatefulWidget {
  const MembershipTransactionsPage({super.key});

  @override
  ConsumerState<MembershipTransactionsPage> createState() =>
      _MembershipTransactionsPageState();
}

class _MembershipTransactionsPageState
    extends ConsumerState<MembershipTransactionsPage> {
  int page = 1;
  String? status;

  MembershipListQuery get query =>
      MembershipListQuery(page: page, status: status);

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(membershipListProvider(query));
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(membershipListProvider(query)),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            const SizedBox(height: AppSpacing.sm),
            _filter(context),
            const SizedBox(height: AppSpacing.md),
            async.when(
              loading: () => const LoadingState(),
              error: (error, _) => ErrorState(
                message: _message(error, 'Membership tidak dapat dimuat.'),
                onRetry: () => ref.invalidate(membershipListProvider(query)),
              ),
              data: _content,
            ),
          ],
        ),
      ),
    );
  }

  Widget _filter(BuildContext context) => DropdownButtonFormField<String?>(
    initialValue: status,
    isExpanded: true,
    decoration: const InputDecoration(labelText: 'Status membership'),
    items: const [
      DropdownMenuItem<String?>(value: null, child: Text('Semua status')),
      DropdownMenuItem(value: 'pending', child: Text('Pending')),
      DropdownMenuItem(value: 'aktif', child: Text('Aktif')),
      DropdownMenuItem(value: 'expired', child: Text('Expired')),
    ],
    onChanged: (value) => setState(() {
      status = value;
      page = 1;
    }),
  );

  Widget _content(PageResult<MembershipModel> result) {
    if (result.items.isEmpty) {
      return const EmptyState(message: 'Belum ada transaksi membership.');
    }
    return Column(
      children: [
        for (final item in result.items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              child: InkWell(
                onTap: () =>
                    context.push('/membership-transactions/${item.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MobileCardHeader(
                      title: item.member?.name ?? 'Member #${item.memberId}',
                      status: item.status ?? '-',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    MobileMetaRow(
                      label: 'Paket',
                      value: item.package?.name ?? 'Paket #${item.packageId}',
                    ),
                    MobileMetaRow(
                      label: 'Periode',
                      value:
                          '${formatMobileDate(item.startDate)} s/d ${formatMobileDate(item.endDate)}',
                    ),
                    MobileMetaRow(
                      label: 'Snapshot harga',
                      value: formatMobileCurrency(item.packagePriceSnapshot),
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
    runSpacing: AppSpacing.xs,
    crossAxisAlignment: WrapCrossAlignment.center,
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
