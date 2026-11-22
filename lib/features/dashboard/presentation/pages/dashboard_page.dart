import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_colors.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';
import 'package:powergym_mobile/features/dashboard/data/models/dashboard_models.dart';
import 'package:powergym_mobile/features/dashboard/presentation/viewmodels/dashboard_providers.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  String _period = 'today';
  DateTimeRange? _customRange;
  String _ownerSection = 'summary';

  DashboardQuery get _query => DashboardQuery(
    period: _period,
    start: _formatDate(_customRange?.start),
    end: _formatDate(_customRange?.end),
  );

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final user = auth.user;
    final role = user?.roleName;
    final asyncDashboard = ref.watch(dashboardProvider(_query));

    ref.listen(dashboardProvider(_query), (_, next) {
      if (next.error is UnauthorizedException) {
        ref.read(authControllerProvider.notifier).handleUnauthorized();
      }
    });

    if (user == null || role == null) {
      return const EmptyState(message: 'Data pengguna belum tersedia.');
    }

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(dashboardProvider(_query)),
      color: AppColors.primary,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          if (role == 'Owner')
            Align(
              alignment: Alignment.centerLeft,
              child: _periodButton(context),
            ),
          const SizedBox(height: AppSpacing.sm),
          asyncDashboard.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.xxl),
              child: LoadingState(),
            ),
            error: (error, _) => ErrorState(
              message: error is AppException
                  ? error.userMessage
                  : 'Dashboard tidak dapat dimuat.',
              onRetry: () => ref.invalidate(dashboardProvider(_query)),
            ),
            data: (data) => _DashboardDataView(
              data: data,
              authenticatedRole: role,
              ownerSection: _ownerSection,
              onOwnerSectionChanged: (value) =>
                  setState(() => _ownerSection = value),
            ),
          ),
        ],
      ),
    );
  }

  Widget _periodButton(BuildContext context) => OutlinedButton.icon(
    onPressed: () => _showPeriodSheet(context),
    icon: const Icon(Icons.date_range_outlined),
    label: Text(_periodLabel),
  );

  String get _periodLabel => switch (_period) {
    'last_7_days' => '7 hari',
    'current_month' => 'Bulan ini',
    'custom' => 'Custom',
    _ => 'Hari ini',
  };

  Future<void> _showPeriodSheet(BuildContext context) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in const {
              'today': 'Hari ini',
              'last_7_days': '7 hari terakhir',
              'current_month': 'Bulan berjalan',
              'custom': 'Custom',
            }.entries)
              ListTile(
                title: Text(item.value),
                trailing: _period == item.key
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.of(context).pop(item.key),
              ),
          ],
        ),
      ),
    );
    if (!mounted || selected == null) return;
    if (selected == 'custom') {
      if (!context.mounted) return;
      final range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2020),
        lastDate: DateTime.now(),
        initialDateRange: _customRange,
        helpText: 'Pilih periode dashboard',
        cancelText: 'Batal',
        confirmText: 'Terapkan',
      );
      if (!mounted || range == null) return;
      setState(() {
        _period = 'custom';
        _customRange = DateTimeRange(
          start: DateTime(range.start.year, range.start.month, range.start.day),
          end: DateTime(range.end.year, range.end.month, range.end.day),
        );
      });
    } else {
      setState(() {
        _period = selected;
        _customRange = null;
      });
    }
  }

  static String? _formatDate(DateTime? value) => value == null
      ? null
      : '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}

class _DashboardDataView extends StatelessWidget {
  const _DashboardDataView({
    required this.data,
    required this.authenticatedRole,
    required this.ownerSection,
    required this.onOwnerSectionChanged,
  });
  final DashboardData data;
  final String authenticatedRole;
  final String ownerSection;
  final ValueChanged<String> onOwnerSectionChanged;

  @override
  Widget build(BuildContext context) {
    if (data.role != authenticatedRole) {
      return const ErrorState(
        message: 'Data dashboard tidak sesuai dengan sesi pengguna.',
      );
    }
    final cards = switch (data.role) {
      'Owner' => _ownerCards(data, ownerSection),
      'Admin' => _adminCards(data),
      'Kasir' => _kasirCards(data),
      _ => const <_DashboardCardData>[],
    };
    if (cards.isEmpty) {
      return const EmptyState(message: 'Belum ada ringkasan dashboard.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(data.periodLabel, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: AppSpacing.sm),
        if (data.role == 'Owner') ...[
          _OwnerSectionSelector(
            selected: ownerSection,
            onChanged: onOwnerSectionChanged,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        ...cards.map(
          (card) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _DashboardCard(data: card),
          ),
        ),
        if (data.alerts.isNotEmpty) _AlertsCard(alerts: data.alerts),
      ],
    );
  }
}

extension on DashboardData {
  String get periodLabel =>
      '${formatMobileDateRange(period.start, period.end)} (${period.timezone})';
}

List<_DashboardCardData> _ownerCards(DashboardData data, String section) {
  return switch (section) {
    'finance' => [
      _DashboardCardData(
        'Total pendapatan',
        data.money('total_revenue'),
        Icons.account_balance_wallet_outlined,
      ),
      _DashboardCardData(
        'Pendapatan produk',
        data.money('product_revenue'),
        Icons.point_of_sale_outlined,
      ),
      _DashboardCardData(
        'Pendapatan membership',
        data.money('membership_revenue'),
        Icons.card_membership_outlined,
      ),
      _DashboardCardData(
        'Pendapatan visit',
        data.money('visit_revenue'),
        Icons.directions_walk_outlined,
      ),
      _DashboardCardData(
        'HPP',
        data.money('total_hpp'),
        Icons.receipt_long_outlined,
      ),
      _DashboardCardData(
        'Keuntungan produk',
        data.productProfit == null
            ? 'Belum lengkap'
            : data.money('product_profit'),
        Icons.trending_up_outlined,
      ),
      _DashboardCardData(
        'Total Nilai Pembelian',
        data.purchaseTotalValue,
        Icons.shopping_cart_outlined,
      ),
      _DashboardCardData(
        'Pengeluaran Pembelian',
        data.purchaseExpenseAmount,
        Icons.payments_outlined,
      ),
      _DashboardCardData(
        'Tagihan Belum Dibayar',
        data.purchaseOutstanding,
        Icons.account_balance_outlined,
      ),
    ],
    'operations' => [
      _DashboardCardData(
        'Member baru',
        data.countDisplay('new_members'),
        Icons.person_add_outlined,
      ),
      _DashboardCardData(
        'Membership aktif',
        data.countDisplay('active_members'),
        Icons.card_membership_outlined,
      ),
      _DashboardCardData(
        'Check-in member',
        data.countDisplay('today_checkins'),
        Icons.login_outlined,
      ),
      _DashboardCardData(
        'Kunjungan non-member',
        data.countDisplay('today_visits'),
        Icons.directions_walk_outlined,
      ),
      _DashboardCardData(
        'Transaksi produk',
        data.countDisplay('product_transactions'),
        Icons.point_of_sale_outlined,
      ),
      _DashboardCardData(
        'Request menunggu keputusan',
        data.countDisplay('pending_purchase_requests'),
        Icons.pending_actions_outlined,
      ),
    ],
    'inventory' => [
      _DashboardCardData(
        'Total Produk Terdaftar',
        data.countDisplay('total_registered_products'),
        Icons.inventory_2_outlined,
      ),
      _DashboardCardData(
        'Produk Aktif',
        data.countDisplay('total_active_products'),
        Icons.inventory_2_outlined,
      ),
      _DashboardCardData(
        'Total unit stok',
        data.countDisplay('total_stock_units'),
        Icons.stacked_bar_chart_outlined,
      ),
      _DashboardCardData(
        'Produk Stok Menipis',
        data.countDisplay('low_stock_products'),
        Icons.warning_amber_outlined,
      ),
      _DashboardCardData(
        'Produk Stok Habis',
        data.countDisplay('out_of_stock_products'),
        Icons.remove_shopping_cart_outlined,
      ),
      _DashboardCardData(
        'Nilai persediaan terkini',
        data.money('inventory_asset_value'),
        Icons.inventory_2_outlined,
      ),
      _DashboardCardData(
        'Request menunggu persetujuan',
        data.countDisplay('pending_purchase_requests'),
        Icons.pending_actions_outlined,
      ),
    ],
    _ => [
      _DashboardCardData(
        'Total Member Terdaftar',
        data.countDisplay('total_registered_members'),
        Icons.people_outline,
      ),
      _DashboardCardData(
        'Membership Berlaku',
        data.countDisplay('valid_memberships'),
        Icons.card_membership_outlined,
      ),
      _DashboardCardData(
        'Membership Kedaluwarsa',
        data.countDisplay('expired_memberships'),
        Icons.event_busy_outlined,
      ),
      _DashboardCardData(
        'Total pendapatan',
        data.money('total_revenue'),
        Icons.account_balance_wallet_outlined,
      ),
      _DashboardCardData(
        'Transaksi produk',
        data.countDisplay('product_transactions'),
        Icons.point_of_sale_outlined,
      ),
      _DashboardCardData(
        'Member aktif',
        data.countDisplay('active_members'),
        Icons.people_outline,
      ),
      _DashboardCardData(
        'Check-in hari ini',
        data.countDisplay('today_checkins'),
        Icons.login_outlined,
      ),
      _DashboardCardData(
        'Request menunggu persetujuan',
        data.countDisplay('pending_purchase_requests'),
        Icons.pending_actions_outlined,
      ),
      _DashboardCardData(
        'Nilai persediaan terkini',
        data.money('inventory_asset_value'),
        Icons.inventory_2_outlined,
      ),
      _DashboardCardData(
        'Keuntungan produk',
        data.productProfit == null
            ? 'Belum lengkap'
            : data.money('product_profit'),
        Icons.trending_up_outlined,
      ),
      _DashboardCardData(
        'Pengeluaran Pembelian',
        data.purchaseExpenseAvailable
            ? data.purchaseExpenseAmount
            : data.purchaseExpenseLabel,
        Icons.info_outline,
      ),
    ],
  };
}

class _OwnerSectionSelector extends StatelessWidget {
  const _OwnerSectionSelector({
    required this.selected,
    required this.onChanged,
  });
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children:
          const [
                ('summary', 'Ringkasan'),
                ('finance', 'Keuangan'),
                ('operations', 'Operasional'),
                ('inventory', 'Persediaan & Pengadaan'),
              ]
              .map(
                (entry) => ChoiceChip(
                  label: Text(entry.$2),
                  selected: selected == entry.$1,
                  onSelected: (_) => onChanged(entry.$1),
                ),
              )
              .toList(),
    ),
  );
}

List<_DashboardCardData> _adminCards(DashboardData data) => [
  _DashboardCardData(
    'Produk dengan Stok Menipis',
    data.countDisplay('low_stock_products'),
    Icons.warning_amber_outlined,
  ),
  _DashboardCardData(
    'Permintaan Menunggu Persetujuan',
    data.countDisplay('pending_purchase_requests'),
    Icons.pending_actions_outlined,
  ),
  _DashboardCardData(
    'Request disetujui',
    data.countDisplay('approved_purchase_requests'),
    Icons.check_circle_outline,
  ),
  _DashboardCardData(
    'Request ditolak',
    data.countDisplay('rejected_purchase_requests'),
    Icons.cancel_outlined,
  ),
  _DashboardCardData(
    'Produk aktif',
    data.countDisplay('total_active_products'),
    Icons.inventory_2_outlined,
  ),
  _DashboardCardData(
    'Total unit stok',
    data.countDisplay('total_stock_units'),
    Icons.stacked_bar_chart_outlined,
  ),
];

List<_DashboardCardData> _kasirCards(DashboardData data) {
  final visits =
      (data.kpis['visits'] as Map?)?.cast<String, dynamic>() ?? const {};
  final sales =
      (data.kpis['sales'] as Map?)?.cast<String, dynamic>() ?? const {};
  final payments =
      (data.kpis['membership_payments'] as Map?)?.cast<String, dynamic>() ??
      const {};
  String money(Object? value) => formatMobileCurrency(value);
  return [
    _DashboardCardData(
      'Member aktif',
      data.countDisplay('active_members'),
      Icons.people_outline,
    ),
    _DashboardCardData(
      'Check-in hari ini',
      data.countDisplay('today_checkins'),
      Icons.login_outlined,
    ),
    _DashboardCardData(
      'Total Kunjungan',
      formatMobileNumber(visits['total_visits']),
      Icons.directions_walk_outlined,
      detail:
          'Berhasil ${formatMobileNumber(visits['successful_visits'])} · Menunggu ${formatMobileNumber(visits['pending_visits'])} · Dibatalkan ${formatMobileNumber(visits['cancelled_visits'])}',
    ),
    _DashboardCardData(
      'Penjualan berhasil',
      money(sales['successful_amount']),
      Icons.point_of_sale_outlined,
    ),
    _DashboardCardData(
      'Membership berhasil',
      money(payments['successful_amount']),
      Icons.card_membership_outlined,
    ),
  ];
}

class _DashboardCardData {
  const _DashboardCardData(this.label, this.value, this.icon, {this.detail});
  final String label, value;
  final IconData icon;
  final String? detail;
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({required this.data});
  final _DashboardCardData data;
  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      children: [
        Icon(data.icon, color: AppColors.primary),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(data.label, style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 4),
              Text(
                data.value,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: AppColors.textPrimary),
              ),
              if (data.detail != null)
                Text(
                  data.detail!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _AlertsCard extends StatelessWidget {
  const _AlertsCard({required this.alerts});
  final List<DashboardAlert> alerts;
  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Peringatan', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        ...alerts.map(
          (alert) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppColors.warning,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(alert.message)),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
