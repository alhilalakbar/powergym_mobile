import 'dart:typed_data';

import 'package:powergym_mobile/features/membership_transactions/data/models/membership_transaction_models.dart';
import 'package:powergym_mobile/features/sales/data/models/sales_models.dart';
import 'package:powergym_mobile/features/visits/data/models/visit_models.dart';
import 'package:powergym_mobile/features/printer/data/models/printer_models.dart';
import 'package:powergym_mobile/core/printer/thermal_printer_service.dart';
import 'package:powergym_mobile/shared/transactions/receipt_data.dart';
import 'package:powergym_mobile/shared/transactions/receipt_renderers.dart';

class GeneratedTransactionReceipt {
  const GeneratedTransactionReceipt({
    required this.bytes,
    required this.filename,
    required this.title,
    required this.status,
  });
  final Uint8List bytes;
  final String filename;
  final String title;
  final String status;
  bool get canPrint => status == 'berhasil';
}

class TransactionReceiptActions {
  static Future<GeneratedTransactionReceipt> membership(
    MembershipPaymentModel payment,
  ) async => GeneratedTransactionReceipt(
    bytes: await ReceiptPdfRenderer.membership(
      MembershipReceiptData.fromModel(payment),
    ),
    filename: 'membership-${payment.code}.pdf',
    title: 'Nota ${payment.code}',
    status: payment.status ?? 'pending',
  );
  static Future<GeneratedTransactionReceipt> sales(SaleModel sale) async =>
      GeneratedTransactionReceipt(
        bytes: await ReceiptPdfRenderer.sales(SalesReceiptData.fromModel(sale)),
        filename: 'sale-${sale.code}.pdf',
        title: 'Nota ${sale.code}',
        status: sale.status,
      );
  static Future<GeneratedTransactionReceipt> visit(VisitModel visit) async =>
      GeneratedTransactionReceipt(
        bytes: await ReceiptPdfRenderer.visit(
          VisitReceiptData.fromModel(visit),
        ),
        filename: 'visit-${visit.code}.pdf',
        title: 'Receipt ${visit.code}',
        status: visit.status,
      );

  static Future<void> printMembership(
    MembershipPaymentModel payment,
    PrinterConfig printer,
  ) async => _print(
    ReceiptEscPosRenderer.membership(MembershipReceiptData.fromModel(payment)),
    printer,
  );
  static Future<void> printSales(SaleModel sale, PrinterConfig printer) async =>
      _print(
        ReceiptEscPosRenderer.sales(SalesReceiptData.fromModel(sale)),
        printer,
      );
  static Future<void> printVisit(
    VisitModel visit,
    PrinterConfig printer,
  ) async => _print(
    ReceiptEscPosRenderer.visit(VisitReceiptData.fromModel(visit)),
    printer,
  );

  static Future<void> _print(List<int> bytes, PrinterConfig printer) async {
    final service = ThermalPrinterService.instance;
    await service.ensureConnected(printer);
    await service.printBytes(bytes);
  }
}
