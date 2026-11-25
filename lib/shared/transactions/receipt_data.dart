import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/features/membership_transactions/data/models/membership_transaction_models.dart';
import 'package:powergym_mobile/features/sales/data/models/sales_models.dart';
import 'package:powergym_mobile/features/visits/data/models/visit_models.dart';

enum ReceiptStatus { successful, pending, cancelled }

String receiptStatusLabel(String? status) => switch (status) {
  'berhasil' => 'BERHASIL',
  'dibatalkan' => 'DIBATALKAN',
  _ => 'BELUM DIBAYAR',
};

ReceiptStatus receiptStatus(String? status) => switch (status) {
  'berhasil' => ReceiptStatus.successful,
  'dibatalkan' => ReceiptStatus.cancelled,
  _ => ReceiptStatus.pending,
};

class ReceiptLine {
  const ReceiptLine({
    required this.name,
    required this.quantity,
    required this.subtotal,
  });
  final String name;
  final String quantity;
  final String subtotal;
}

class MembershipReceiptData {
  const MembershipReceiptData({
    required this.code,
    required this.date,
    required this.member,
    required this.memberCode,
    required this.packageName,
    required this.duration,
    required this.startDate,
    required this.endDate,
    required this.amount,
    required this.method,
    required this.status,
  });
  final String code,
      date,
      member,
      memberCode,
      packageName,
      amount,
      method,
      status;
  final int? duration;
  final String? startDate, endDate;
  ReceiptStatus get statusKind => receiptStatus(status);
  String get statusLabel => receiptStatusLabel(status);
  factory MembershipReceiptData.fromModel(MembershipPaymentModel payment) {
    final membership = payment.membership;
    return MembershipReceiptData(
      code: payment.code,
      date: formatMobileDate(payment.paymentDate),
      member: membership?.member?.name ?? 'Member #${payment.membershipId}',
      memberCode: membership?.member?.code ?? '—',
      packageName:
          membership?.package?.name ?? 'Membership #${payment.membershipId}',
      duration: membership?.packageDurationSnapshot,
      startDate: membership?.startDate == null
          ? null
          : formatMobileDate(membership!.startDate),

      endDate: membership?.endDate == null
          ? null
          : formatMobileDate(membership!.endDate),
      amount: formatMobileCurrency(payment.amount),
      method: payment.method.toUpperCase(),
      status: payment.status ?? 'pending',
    );
  }
}

class SalesReceiptData {
  const SalesReceiptData({
    required this.code,
    required this.date,
    required this.lines,
    required this.total,
    required this.method,
    required this.status,
    this.operatorName,
    this.successfulAt,
  });
  final String code, date, total, method, status;
  final List<ReceiptLine> lines;
  final String? operatorName, successfulAt;
  ReceiptStatus get statusKind => receiptStatus(status);
  String get statusLabel => receiptStatusLabel(status);
  factory SalesReceiptData.fromModel(SaleModel sale) => SalesReceiptData(
    code: sale.code,
    date: formatMobileDate(sale.saleDate),
    lines: sale.details
        .map(
          (detail) => ReceiptLine(
            name: detail.product?.name ?? 'Produk #${detail.productId}',
            quantity:
                '${formatMobileQuantity(detail.quantity)} x ${formatMobileCurrency(detail.unitPrice)}',
            subtotal: formatMobileCurrency(detail.subtotal),
          ),
        )
        .toList(growable: false),
    total: formatMobileCurrency(sale.total),
    method: sale.method.toUpperCase(),
    status: sale.status,
    successfulAt: formatMobileDate(sale.successfulAt),
  );
}

class VisitReceiptData {
  const VisitReceiptData({
    required this.code,
    required this.date,
    required this.fee,
    required this.method,
    required this.status,
    required this.paidAt,
    required this.operatorName,
  });
  final String code, date, fee, method, status, operatorName;
  final String? paidAt;
  ReceiptStatus get statusKind => receiptStatus(status);
  String get statusLabel => receiptStatusLabel(status);
  factory VisitReceiptData.fromModel(VisitModel visit) => VisitReceiptData(
    code: visit.code,
    date: formatMobileDate(visit.visitedAt),
    fee: formatMobileCurrency(visit.fee),
    method: visit.method.toUpperCase(),
    status: visit.status,
    paidAt: visit.paidAt == null ? null : formatMobileDate(visit.paidAt),
    operatorName: visit.operatorName ?? '—',
  );
}
