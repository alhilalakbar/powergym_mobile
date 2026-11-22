import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/network/network_providers.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/reports/data/models/report_models.dart';
import 'package:powergym_mobile/features/reports/data/repositories/report_repository.dart';

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => ReportRepository(ref.watch(apiClientProvider)),
);
final reportSummaryProvider = FutureProvider.autoDispose
    .family<ReportSummary, ({String? start, String? end})>(
      (ref, q) => ref
          .watch(reportRepositoryProvider)
          .summary(start: q.start, end: q.end),
    );
final reportTrendsProvider = FutureProvider.autoDispose
    .family<List<ReportTrend>, ({String period, String start, String end})>(
      (ref, q) => ref
          .watch(reportRepositoryProvider)
          .trends(period: q.period, start: q.start, end: q.end),
    );
final reportComparisonProvider = FutureProvider.autoDispose
    .family<ReportComparison, ({String period, String start, String end})>(
      (ref, q) => ref
          .watch(reportRepositoryProvider)
          .comparison(period: q.period, start: q.start, end: q.end),
    );
final reportTransactionsProvider = FutureProvider.autoDispose
    .family<
      PageResult<ReportTransaction>,
      ({
        String category,
        String status,
        String search,
        String? start,
        String? end,
        int page,
      })
    >(
      (ref, q) => ref
          .watch(reportRepositoryProvider)
          .transactions(
            category: q.category,
            status: q.status,
            search: q.search,
            start: q.start,
            end: q.end,
            page: q.page,
          ),
    );
final reportProductsProvider = FutureProvider.autoDispose
    .family<
      PageResult<Map<String, dynamic>>,
      ({String? start, String? end, int page})
    >(
      (ref, q) => ref
          .watch(reportRepositoryProvider)
          .products(start: q.start, end: q.end, page: q.page),
    );
final reportPaymentMethodsProvider = FutureProvider.autoDispose
    .family<
      Map<String, List<Map<String, dynamic>>>,
      ({String? start, String? end})
    >(
      (ref, q) => ref
          .watch(reportRepositoryProvider)
          .paymentMethods(start: q.start, end: q.end),
    );
final membershipReportProvider = FutureProvider.autoDispose
    .family<
      ReportModuleData,
      ({String? start, String? end, int page, String? status, String search})
    >(
      (ref, q) => ref
          .watch(reportRepositoryProvider)
          .membership(
            start: q.start,
            end: q.end,
            page: q.page,
            status: q.status,
            search: q.search,
          ),
    );
final checkinReportProvider = FutureProvider.autoDispose
    .family<
      ReportModuleData,
      ({
        String start,
        String end,
        int page,
        int? memberId,
        int? operatorId,
        int? rfidId,
      })
    >(
      (ref, q) => ref
          .watch(reportRepositoryProvider)
          .checkins(
            start: q.start,
            end: q.end,
            page: q.page,
            memberId: q.memberId,
            operatorId: q.operatorId,
            rfidId: q.rfidId,
          ),
    );
final inventoryReportProvider = FutureProvider.autoDispose
    .family<ReportModuleData, ({int page, String search, int? categoryId})>(
      (ref, q) => ref
          .watch(reportRepositoryProvider)
          .inventory(page: q.page, search: q.search, categoryId: q.categoryId),
    );
final purchasingReportProvider = FutureProvider.autoDispose
    .family<
      PageResult<PurchasingReport>,
      ({
        int page,
        String? dateFrom,
        String? dateTo,
        String search,
        String? receiptStatus,
        String? paymentStatus,
        String? purchaseStatus,
        int? supplierId,
      })
    >(
      (ref, q) => ref
          .watch(reportRepositoryProvider)
          .purchases(
            page: q.page,
            dateFrom: q.dateFrom,
            dateTo: q.dateTo,
            search: q.search,
            receiptStatus: q.receiptStatus,
            paymentStatus: q.paymentStatus,
            purchaseStatus: q.purchaseStatus,
            supplierId: q.supplierId,
          ),
    );
final purchasingReportDetailProvider = FutureProvider.autoDispose
    .family<PurchasingReport, int>(
      (ref, id) => ref.watch(reportRepositoryProvider).purchase(id),
    );

final exportHistoryProvider = FutureProvider.autoDispose
    .family<PageResult<ExportHistoryItem>, int>(
      (ref, page) =>
          ref.watch(reportRepositoryProvider).exportHistory(page: page),
    );
