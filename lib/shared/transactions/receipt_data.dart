import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/features/membership_transactions/data/models/membership_transaction_models.dart';
import 'package:powergym_mobile/features/sales/data/models/sales_models.dart';
import 'package:powergym_mobile/features/visits/data/models/visit_models.dart';

enum ReceiptKind { sales, membershipPayment, visit }

enum ReceiptStatus { successful, pending, cancelled }

enum ReceiptMethod { cash, qris, unknown }

enum MembershipDurationUnit { month }

String receiptStatusLabel(String? status) => switch (status) {
  'berhasil' => 'BERHASIL',
  'dibatalkan' => 'DIBATALKAN',
  'pending' => 'BELUM DIBAYAR',
  _ => 'STATUS TIDAK DIKETAHUI',
};

ReceiptStatus receiptStatus(String? status) => switch (status) {
  'berhasil' => ReceiptStatus.successful,
  'dibatalkan' => ReceiptStatus.cancelled,
  'pending' => ReceiptStatus.pending,
  _ => ReceiptStatus.pending,
};

ReceiptMethod receiptMethod(String? method) => switch (method?.toLowerCase()) {
  'tunai' => ReceiptMethod.cash,
  'qris' => ReceiptMethod.qris,
  _ => ReceiptMethod.unknown,
};

String receiptMethodLabel(String? method) => switch (receiptMethod(method)) {
  ReceiptMethod.cash => 'TUNAI',
  ReceiptMethod.qris => 'QRIS',
  ReceiptMethod.unknown => 'TIDAK DIKETAHUI',
};

class ReceiptMembershipPeriod {
  const ReceiptMembershipPeriod({this.startDate, this.endDate});

  final String? startDate;
  final String? endDate;
}

class ReceiptLine {
  const ReceiptLine({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  final String name;
  final String quantity;
  final String unitPrice;
  final String subtotal;
}
class ReceiptData {
  const ReceiptData({
    this.kind = ReceiptKind.sales,
    required this.title,
    required this.code,
    required this.date,
    required this.total,
    required this.method,
    required this.status,
    required this.lines,
    this.member,
    this.memberCode,
    this.operatorName,
    this.packageName,
    this.duration,
    this.startDate,
    this.endDate,
    this.durationUnit,
    this.membershipPeriod,
    this.successfulAt,
  });

  final ReceiptKind kind;
  final String title;
  final String code;
  final String date;
  final String total;
  final String method;
  final String status;
  final List<ReceiptLine> lines;
  final String? member;
  final String? memberCode;
  final String? operatorName;
  final String? packageName;
  final int? duration;
  final String? startDate;
  final String? endDate;
  final MembershipDurationUnit? durationUnit;
  final ReceiptMembershipPeriod? membershipPeriod;
  final String? successfulAt;

  String get statusLabel => receiptStatusLabel(status);

  factory ReceiptData.membership(MembershipPaymentModel payment) {
    final membership = payment.membership;
    final packageName =
        membership?.package?.name ?? 'Membership #${payment.membershipId}';
    final duration = membership?.packageDurationSnapshot;
    final amount = formatMobileCurrency(payment.amount);

    return ReceiptData(
      kind: ReceiptKind.membershipPayment,
      title: 'NOTA PEMBAYARAN MEMBERSHIP',
      code: payment.code,
      date: _formatReceiptDateTime(payment.paymentDate),
      member: membership?.member?.name,
      memberCode: membership?.member?.code,
      operatorName: null,
      packageName: packageName,
      duration: duration,
      startDate: membership?.startDate == null
          ? null
          : formatMobileDate(membership!.startDate),
      endDate: membership?.endDate == null
          ? null
          : formatMobileDate(membership!.endDate),
      durationUnit: duration == null ? null : MembershipDurationUnit.month,
      membershipPeriod: membership == null
          ? null
          : ReceiptMembershipPeriod(
              startDate: membership.startDate == null
                  ? null
                  : formatMobileDate(membership.startDate),
              endDate: membership.endDate == null
                  ? null
                  : formatMobileDate(membership.endDate),
            ),
      total: amount,
      method: receiptMethodLabel(payment.method),
      status: payment.status ?? 'unknown',
      lines: [
        ReceiptLine(
          name: packageName,
          quantity: '1',
          unitPrice: amount,
          subtotal: amount,
        ),
      ],
      successfulAt: payment.successfulAt == null
          ? null
          : _formatReceiptDateTime(payment.successfulAt),
    );
  }

  factory ReceiptData.sales(SaleModel sale) => ReceiptData(
    kind: ReceiptKind.sales,
    title: 'NOTA PENJUALAN PRODUK',
    code: sale.code,
    date: _formatReceiptDateTime(sale.saleDate),
    lines: sale.details
        .map(
          (detail) => ReceiptLine(
            name: detail.product?.name ?? 'Produk #${detail.productId}',
            quantity: formatMobileQuantity(detail.quantity),
            unitPrice: formatMobileCurrency(detail.unitPrice),
            subtotal: formatMobileCurrency(detail.subtotal),
          ),
        )
        .toList(growable: false),
    total: formatMobileCurrency(sale.total),
    method: receiptMethodLabel(sale.method),
    status: sale.status,
    successfulAt: sale.successfulAt == null
        ? null
        : _formatReceiptDateTime(sale.successfulAt),
  );

  factory ReceiptData.visit(VisitModel visit) => ReceiptData(
    kind: ReceiptKind.visit,
    title: 'BUKTI PEMBAYARAN VISIT',
    code: visit.code,
    date: _formatReceiptDateTime(visit.visitedAt),
    lines: const [],
    total: formatMobileCurrency(visit.fee),
    method: receiptMethodLabel(visit.method),
    status: visit.status,
    operatorName: visit.operatorName,
    successfulAt: visit.paidAt == null
        ? null
        : _formatReceiptDateTime(visit.paidAt),
  );
}

String _formatReceiptDateTime(dynamic value) {
  if (value == null) return '-';

  final parsed = DateTime.tryParse(value.toString());
  if (parsed == null) return formatMobileDate(value);
  final local = parsed.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final year = local.year.toString();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');

  return '$day-$month-$year - $hour:$minute WIB';
}