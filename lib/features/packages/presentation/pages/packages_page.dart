import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/widgets/app_list_card.dart';
import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_colors.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';
import 'package:powergym_mobile/features/packages/data/models/membership_package_model.dart';
import 'package:powergym_mobile/features/packages/data/queries/membership_package_query.dart';
import 'package:powergym_mobile/features/packages/presentation/viewmodels/membership_package_providers.dart';

class PackagesPage extends ConsumerStatefulWidget {
  const PackagesPage({super.key});
  @override
  ConsumerState<PackagesPage> createState() => _PackagesPageState();
}

class _PackagesPageState extends ConsumerState<PackagesPage> {
  final search = TextEditingController();
  Timer? timer;
  int page = 1;
  String value = '';
  bool get auth => [
    'Owner',
    'Admin',
  ].contains(ref.watch(authControllerProvider).user?.roleName);
  MembershipPackageQuery get query =>
      MembershipPackageQuery(page: page, search: value, status: 'aktif');
  @override
  void dispose() {
    timer?.cancel();
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(packageListProvider(query));
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(packageListProvider),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: search,
            decoration: const InputDecoration(
              labelText: 'Cari kode atau nama paket',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: _searchChanged,
          ),
          const SizedBox(height: 8),
          const SizedBox(height: 12),
          async.when(
            loading: () => const LoadingState(),
            error: (e, _) => ErrorState(
              message: e is AppException
                  ? e.userMessage
                  : 'Paket tidak dapat dimuat.',
              onRetry: () => ref.invalidate(packageListProvider(query)),
            ),
            data: _list,
          ),
        ],
      ),
    );
  }

  void _searchChanged(String v) {
    timer?.cancel();
    timer = Timer(const Duration(milliseconds: 350), () {
      if (mounted)
        setState(() {
          value = v.trim();
          page = 1;
        });
    });
  }

  Widget _list(PageResult<MembershipPackageModel> result) {
    if (result.items.isEmpty)
      return EmptyState(
        message: value.isEmpty ? 'Belum ada paket.' : 'Paket tidak ditemukan.',
      );
    return Column(
      children: [for (final p in result.items) _card(p), _pager(result)],
    );
  }

  Widget _card(MembershipPackageModel p) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: AppListCard(
      onTap: () => context.push('/memberships/${p.id}'),
      leading: const Icon(
        Icons.card_membership_outlined,
        color: AppColors.primary,
      ),
      title: Text(p.name, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text('${p.code} · ${p.duration} bulan'),
      content: Text(formatMobileCurrency(p.price)),
    ),
  );
  Widget _pager(PageResult<MembershipPackageModel> r) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    runSpacing: 8,
    children: [
      Text('Halaman ${r.meta.currentPage} dari ${r.meta.lastPage}'),
      Row(
        children: [
          IconButton(
            onPressed: page > 1 ? () => setState(() => page--) : null,
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            onPressed: page < r.meta.lastPage
                ? () => setState(() => page++)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    ],
  );
}
