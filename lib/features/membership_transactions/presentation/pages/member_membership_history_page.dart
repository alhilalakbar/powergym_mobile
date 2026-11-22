import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/membership_transactions/data/models/membership_transaction_models.dart';
import 'package:powergym_mobile/features/membership_transactions/presentation/viewmodels/membership_transaction_providers.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';

class MemberMembershipHistoryPage extends ConsumerStatefulWidget {
  const MemberMembershipHistoryPage({
    required this.memberId,
    this.memberName,
    this.memberCode,
    super.key,
  });

  final int memberId;
  final String? memberName;
  final String? memberCode;

  @override
  ConsumerState<MemberMembershipHistoryPage> createState() =>
      _MemberMembershipHistoryPageState();
}

class _MemberMembershipHistoryPageState
    extends ConsumerState<MemberMembershipHistoryPage> {
  int page = 1;

  @override
  Widget build(BuildContext context) {
    final query = MemberTransactionHistoryQuery(
      memberId: widget.memberId,
      page: page,
    );
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          if (widget.memberName != null || widget.memberCode != null)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.memberName != null)
                    Text(
                      widget.memberName!,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  if (widget.memberCode != null) Text(widget.memberCode!),
                ],
              ),
            ),
          if (widget.memberName != null || widget.memberCode != null)
            const SizedBox(height: AppSpacing.md),
          ref
              .watch(memberMembershipHistoryProvider(query))
              .when(
                loading: () => const LoadingState(),
                error: (error, _) => ErrorState(
                  message: error is AppException
                      ? error.userMessage
                      : 'Riwayat membership tidak dapat dimuat.',
                  onRetry: () =>
                      ref.invalidate(memberMembershipHistoryProvider(query)),
                ),
                data: (result) => result.items.isEmpty
                    ? const EmptyState(message: 'Belum ada riwayat membership.')
                    : _content(context, result),
              ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, PageResult<MembershipModel> result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in result.items) ...[
          AppCard(
            child: InkWell(
              onTap: () => context.push('/membership-transactions/${item.id}'),
              child: _membershipCard(context, item),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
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

  Widget _membershipCard(BuildContext context, MembershipModel item) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MobileCardHeader(
            title: 'Membership #${item.id}',
            status: item.status,
          ),
          const SizedBox(height: AppSpacing.sm),
          MobileMetaRow(label: 'Nama paket', value: item.package?.name ?? '-'),
          MobileMetaRow(
            label: 'Tanggal mulai',
            value: formatMobileDate(item.startDate),
          ),
          MobileMetaRow(
            label: 'Tanggal berakhir',
            value: formatMobileDate(item.endDate),
          ),
          MobileMetaRow(label: 'Status membership', value: item.status ?? '-'),
        ],
      ),
    );
  }
}
