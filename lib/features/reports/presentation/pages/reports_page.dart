import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/mobile_page_header.dart';
import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';
import 'package:powergym_mobile/features/reports/data/models/report_models.dart';
import 'package:powergym_mobile/features/reports/presentation/viewmodels/report_providers.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/identity_picker_dialog.dart';
import 'package:powergym_mobile/features/reports/presentation/formatters/report_value_formatter.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/filters/report_period_filter.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/filters/report_search_filter.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/filters/inventory_report_filter.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/filters/checkin_report_filter.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/filters/purchasing_report_filter.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/transactions/report_transaction_list.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/summary/report_summary_cards.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/summary/report_summary_grid.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/revenue/revenue_trend_view.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/revenue/revenue_comparison_view.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/revenue/payment_method_view.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/purchasing/purchasing_report_card.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/export/export_history_list.dart';

enum ReportKind {
  inventory,
  checkin,
  membership,
  sales,
  visits,
  revenue,
  purchasing,
  exportHistory,
}

class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key, this.initial = ReportKind.inventory});
  final ReportKind initial;
  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  late ReportKind kind = widget.initial;
  String? start, end;
  int page = 1;
  String search = '';
  String status = 'semua';
  String? membershipStatus, purchaseStatus, paymentStatus, receiptStatus;
  int? memberId, operatorId, rfidId;
  IdentitySelection? selectedMember, selectedOperator, selectedRfid;
  int? inventoryCategoryId, supplierId;

  @override
  Widget build(BuildContext context) {
    final title = switch (kind) {
      ReportKind.inventory => 'Laporan Inventaris',
      ReportKind.checkin => 'Laporan Check-in',
      ReportKind.membership => 'Laporan Keanggotaan',
      ReportKind.sales => 'Laporan Penjualan',
      ReportKind.visits => 'Laporan Kunjungan Non-member',
      ReportKind.revenue => 'Laporan Pendapatan',
      ReportKind.purchasing => 'Laporan Pembelian',
      ReportKind.exportHistory => 'Riwayat Ekspor',
    };
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => setState(() {}),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              MobilePageHeader(
                title: title,
                subtitle: 'Data laporan berasal dari server.',
              ),
              const SizedBox(height: 16),
              _kindSelector(),
              const SizedBox(height: 12),
              if (kind != ReportKind.inventory)
                ReportPeriodFilter(onChanged: _periodChanged),
              if (kind == ReportKind.inventory)
                InventoryReportFilter(
                  categoryId: inventoryCategoryId,
                  onChanged: _inventoryChanged,
                  onCategoryChanged: (value) => setState(() {
                    inventoryCategoryId = value;
                    page = 1;
                  }),
                ),
              if (kind == ReportKind.checkin)
                CheckinReportFilter(
                  member: selectedMember,
                  operator: selectedOperator,
                  rfid: selectedRfid,
                  onMember: () => _pickIdentity(IdentityPickerKind.member),
                  onOperator: () => _pickIdentity(IdentityPickerKind.operator),
                  onRfid: () => _pickIdentity(IdentityPickerKind.rfid),
                  onClearMember: () =>
                      _clearIdentity(IdentityPickerKind.member),
                  onClearOperator: () =>
                      _clearIdentity(IdentityPickerKind.operator),
                  onClearRfid: () => _clearIdentity(IdentityPickerKind.rfid),
                ),
              if (kind == ReportKind.purchasing)
                PurchasingReportFilter(
                  receiptStatus: receiptStatus,
                  paymentStatus: paymentStatus,
                  purchaseStatus: purchaseStatus,
                  onChanged: (a, b, c, s) => setState(() {
                    receiptStatus = a;
                    paymentStatus = b;
                    purchaseStatus = c;
                    search = s;
                    page = 1;
                  }),
                  supplierId: supplierId,
                  onSupplierChanged: (value) => setState(() {
                    supplierId = value;
                    page = 1;
                  }),
                ),
              if (kind == ReportKind.membership ||
                  kind == ReportKind.sales ||
                  kind == ReportKind.visits)
                ReportSearchFilter(
                  onChanged: (v) => setState(() {
                    search = v;
                    page = 1;
                  }),
                ),
              const SizedBox(height: 16),
              _content(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kindSelector() => DropdownButtonFormField<ReportKind>(
    initialValue: kind,
    decoration: const InputDecoration(
      labelText: 'Jenis laporan',
      prefixIcon: Icon(Icons.assessment_outlined),
    ),
    items: const [
      DropdownMenuItem(value: ReportKind.inventory, child: Text('Inventaris')),
      DropdownMenuItem(value: ReportKind.checkin, child: Text('Check-in')),
      DropdownMenuItem(
        value: ReportKind.membership,
        child: Text('Keanggotaan'),
      ),
      DropdownMenuItem(value: ReportKind.sales, child: Text('Penjualan')),
      DropdownMenuItem(value: ReportKind.visits, child: Text('Kunjungan')),
      DropdownMenuItem(value: ReportKind.revenue, child: Text('Pendapatan')),
      DropdownMenuItem(value: ReportKind.purchasing, child: Text('Pembelian')),
      DropdownMenuItem(
        value: ReportKind.exportHistory,
        child: Text('Riwayat Ekspor'),
      ),
    ],
    onChanged: (v) => setState(() {
      kind = v!;
      page = 1;
    }),
  );

  Widget _content() => switch (kind) {
    ReportKind.inventory => _inventory(),
    ReportKind.checkin => _checkin(),
    ReportKind.membership => _membership(),
    ReportKind.sales => _sales(),
    ReportKind.visits => _visits(),
    ReportKind.revenue => _revenue(),
    ReportKind.purchasing => _purchasing(),
    ReportKind.exportHistory => _exportHistory(),
  };

  Future<void> _pickIdentity(IdentityPickerKind kind) async {
    final selected = await showIdentityPickerDialog(
      context,
      kind: kind,
      selected: switch (kind) {
        IdentityPickerKind.member => selectedMember,
        IdentityPickerKind.operator => selectedOperator,
        IdentityPickerKind.rfid => selectedRfid,
      },
    );
    if (!mounted || selected == null) return;
    setState(() {
      if (selected.clear) {
        switch (kind) {
          case IdentityPickerKind.member:
            selectedMember = null;
            memberId = null;
          case IdentityPickerKind.operator:
            selectedOperator = null;
            operatorId = null;
          case IdentityPickerKind.rfid:
            selectedRfid = null;
            rfidId = null;
        }
        page = 1;
        return;
      }
      switch (kind) {
        case IdentityPickerKind.member:
          selectedMember = selected;
          memberId = selected.id;
        case IdentityPickerKind.operator:
          selectedOperator = selected;
          operatorId = selected.id;
        case IdentityPickerKind.rfid:
          selectedRfid = selected;
          rfidId = selected.id;
      }
      page = 1;
    });
  }

  void _clearIdentity(IdentityPickerKind kind) => setState(() {
    switch (kind) {
      case IdentityPickerKind.member:
        selectedMember = null;
        memberId = null;
      case IdentityPickerKind.operator:
        selectedOperator = null;
        operatorId = null;
      case IdentityPickerKind.rfid:
        selectedRfid = null;
        rfidId = null;
    }
    page = 1;
  });

  Widget _inventory() {
    final q = (page: page, search: search, categoryId: inventoryCategoryId);
    return ref
        .watch(inventoryReportProvider(q))
        .when(
          data: (d) => _moduleBody(d, 'Stok saat ini', module: 'inventory'),
          loading: () => const LoadingState(),
          error: (e, _) => _error(inventoryReportProvider(q), e),
        );
  }

  Widget _checkin() {
    final q = (
      start: start ?? _today(),
      end: end ?? _today(),
      page: page,
      memberId: memberId,
      operatorId: operatorId,
      rfidId: rfidId,
    );
    return ref
        .watch(checkinReportProvider(q))
        .when(
          data: (d) => _moduleBody(d, 'Aktivitas check-in', module: 'checkins'),
          loading: () => const LoadingState(),
          error: (e, _) => _error(checkinReportProvider(q), e),
        );
  }

  Widget _membership() {
    final q = (
      start: start,
      end: end,
      page: page,
      status: membershipStatus,
      search: search,
    );
    return ref
        .watch(membershipReportProvider(q))
        .when(
          data: (d) =>
              _moduleBody(d, 'Riwayat Keanggotaan', module: 'membership'),
          loading: () => const LoadingState(),
          error: (e, _) => _error(membershipReportProvider(q), e),
        );
  }

  Widget _sales() {
    final q = (
      category: 'product',
      status: status,
      search: search,
      start: start,
      end: end,
      page: page,
    );
    return ref
        .watch(reportTransactionsProvider(q))
        .when(
          data: (r) => _transactions(r),
          loading: () => const LoadingState(),
          error: (e, _) => _error(reportTransactionsProvider(q), e),
        );
  }

  Widget _visits() {
    final q = (
      category: 'visit',
      status: status,
      search: search,
      start: start,
      end: end,
      page: page,
    );
    return ref
        .watch(reportTransactionsProvider(q))
        .when(
          data: (r) => _transactions(r, exportCategory: 'visits'),
          loading: () => const LoadingState(),
          error: (e, _) => _error(reportTransactionsProvider(q), e),
        );
  }

  Widget _exportHistory() => ExportHistoryList(
    page: page,
    onPageChanged: (value) => setState(() => page = value),
  );

  Widget _revenue() {
    final q = (start: start, end: end);
    final queryStart = start ?? _today(), queryEnd = end ?? _today();
    final trend = (period: 'custom', start: queryStart, end: queryEnd);
    return ref
        .watch(reportSummaryProvider(q))
        .when(
          loading: () => const LoadingState(),
          error: (e, _) => _error(reportSummaryProvider(q), e),
          data: (summary) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReportSummaryCards(summary: summary),
              if (!summary.hppComplete)
                const _Warning(
                  message: 'HPP belum lengkap. Profit tidak dapat dianggap sebagai angka final.',
                ),
              _Section(
                title: 'Tren Pendapatan',
                child: ref
                    .watch(reportTrendsProvider(trend))
                    .when(
                      data: (items) => RevenueTrendView(items: items),
                      loading: () => const LinearProgressIndicator(),
                      error: (e, _) => Text('Tren gagal dimuat: $e'),
                    ),
              ),
              _Section(
                title: 'Perbandingan Pendapatan',
                child: ref
                    .watch(reportComparisonProvider(trend))
                    .when(
                      data: (item) => RevenueComparisonView(item: item),
                      loading: () => const LinearProgressIndicator(),
                      error: (e, _) => Text('Perbandingan gagal dimuat: $e'),
                    ),
              ),
              _Section(
                title: 'Metode Pembayaran',
                child: ref
                    .watch(reportPaymentMethodsProvider(q))
                    .when(
                      data: (map) => PaymentMethodView(values: map),
                      loading: () => const LinearProgressIndicator(),
                      error: (e, _) =>
                          Text('Metode pembayaran gagal dimuat: $e'),
                    ),
              ),
            ],
          ),
        );
  }

  Widget _purchasing() {
    final q = (
      page: page,
      dateFrom: start,
      dateTo: end,
      search: search,
      receiptStatus: receiptStatus,
      paymentStatus: paymentStatus,
      purchaseStatus: purchaseStatus,
      supplierId: supplierId,
    );
    return ref
        .watch(purchasingReportProvider(q))
        .when(
          data: (r) => Column(
            children: [
              _export(module: 'purchases'),
              if (r.items.isEmpty)
                const EmptyState(message: 'Belum ada laporan pembelian stok.')
              else
                ...r.items.map((item) => PurchasingReportCard(item: item)),
              _pagination(
                r.meta,
                () => setState(() => page--),
                () => setState(() => page++),
              ),
            ],
          ),
          loading: () => const LoadingState(),
          error: (e, _) => _error(purchasingReportProvider(q), e),
        );
  }

  Widget _moduleBody(
    ReportModuleData d,
    String label, {
    required String module,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _summaryMap(d.summary),
      _export(module: module),
      for (final entry in d.sections.entries)
        if (entry.value.isNotEmpty)
          _Section(title: reportLabel(entry.key), child: _mapList(entry.value)),
      _Section(
        title: label,
        child: d.rows.isEmpty ? const EmptyState() : _mapList(d.rows),
      ),
      _pagination(
        d.meta,
        () => setState(() => page--),
        () => setState(() => page++),
      ),
    ],
  );

  Widget _transactions(
    PageResult<ReportTransaction> r, {
    String exportCategory = 'sales',
  }) => ReportTransactionList(
    result: r,
    emptyMessage: exportCategory == 'visits'
        ? 'Belum ada kunjungan non-member.'
        : 'Belum ada transaksi penjualan.',
    statusFilter: status,
    onStatusChanged: (value) => setState(() {
      status = value;
      page = 1;
    }),
    exportActions: _export(module: exportCategory),
    onTransactionTap: _transactionDetail,
    onPrevious: () => setState(() => page--),
    onNext: () => setState(() => page++),
  );

  Widget _summaryMap(Map<String, dynamic> map) =>
      ReportSummaryGrid(values: map);

  Widget _mapList(List<Map<String, dynamic>> rows) => Column(
    children: rows
        .map(
          (row) => SizedBox(
            width: double.infinity,
            child: AppCard(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: row.entries
                      .where((e) {
                        final key = e.key.toLowerCase();

                        return key != 'id' &&
                            !key.endsWith('_id') &&
                            !key.startsWith('id_');
                      })
                      .map(
                        (e) => MobileDetailField(
                          label: reportLabel(e.key),
                          value: formatReportValue(e.key, e.value),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        )
        .toList(),
  );

  void _transactionDetail(ReportTransaction t) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) =>
        Padding(padding: const EdgeInsets.all(20), child: _mapList([t.values])),
  );

  Widget _export({required String module}) => Align(
    alignment: Alignment.centerRight,
    child: Wrap(
      spacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: () => _doExport(module, 'pdf'),
          icon: const Icon(Icons.picture_as_pdf),
          label: const Text('PDF'),
        ),
        OutlinedButton.icon(
          onPressed: () => _doExport(module, 'xlsx'),
          icon: const Icon(Icons.table_view),
          label: const Text('XLSX'),
        ),
      ],
    ),
  );
  Future<void> _doExport(String module, String format) async {
    try {
      final bytes = module == 'purchases'
          ? await ref
                .read(reportRepositoryProvider)
                .purchaseExport(
                  format: format,
                  query: {
                    if (start != null) 'date_from': start!,
                    if (end != null) 'date_to': end!,
                  },
                )
          : module == 'visits'
          ? await ref
                .read(reportRepositoryProvider)
                .transactionExport(
                  format: format,
                  module: 'legacy',
                  category: 'visits',
                  start: start,
                  end: end,
                  status: status,
                  search: search,
                )
          : await ref
                .read(reportRepositoryProvider)
                .moduleExport(
                  module: module,
                  format: format,
                  start: start,
                  end: end,
                  search: search,
                  categoryId: inventoryCategoryId,
                  memberId: memberId,
                  operatorId: operatorId,
                  rfidId: rfidId,
                  receiptStatus: receiptStatus,
                  paymentStatus: paymentStatus,
                  purchaseStatus: purchaseStatus,
                  supplierId: supplierId,
                );
      final saved = await FilePicker.saveFile(
        fileName: 'laporan-$module.$format',
        bytes: bytes,
      );
      if (mounted && saved != null && saved.toString().isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ekspor berhasil dibuat.')),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Penyimpanan ekspor dibatalkan.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ekspor gagal. Silakan coba lagi.')),
        );
      }
    }
  }

  Widget _error(dynamic provider, Object e) => ErrorState(
    message: 'Gagal memuat laporan: $e',
    onRetry: () => ref.invalidate(provider),
  );
  Widget _pagination(
    PaginationMeta m,
    VoidCallback previous,
    VoidCallback next,
  ) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      IconButton(
        onPressed: m.currentPage > 1 ? previous : null,
        icon: const Icon(Icons.chevron_left),
      ),
      Text('${m.currentPage} / ${m.lastPage}'),
      IconButton(
        onPressed: m.currentPage < m.lastPage ? next : null,
        icon: const Icon(Icons.chevron_right),
      ),
    ],
  );
  void _periodChanged(String? a, String? b) => setState(() {
    start = a;
    end = b;
    page = 1;
  });
  void _inventoryChanged(String v) => setState(() {
    search = v;
    page = 1;
  });
  String _today() {
    final d = DateTime.now();
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

class _Warning extends StatelessWidget {
  const _Warning({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.amber.shade50,
    child: Padding(padding: const EdgeInsets.all(12), child: Text(message)),
  );
}
