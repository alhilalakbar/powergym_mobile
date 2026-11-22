import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:powergym_mobile/shared/transactions/receipt_data.dart';

class ReceiptPdfRenderer {
  static Future<Uint8List> membership(MembershipReceiptData data) => _document('NOTA PEMBAYARAN MEMBERSHIP', data.code, data.date, data.method, data.statusLabel, data.amount, [
    _row('Member', data.member), _row('Kode member', data.memberCode), _row('Paket', data.packageName),
    if (data.duration != null) _row('Durasi', '${data.duration} bulan'),
    if (data.startDate != null || data.endDate != null) _row('Periode', '${data.startDate ?? '—'} - ${data.endDate ?? '—'}'),
  ]);

  static Future<Uint8List> sales(SalesReceiptData data) => _document('NOTA PENJUALAN PRODUK', data.code, data.date, data.method, data.statusLabel, data.total, [
    for (final line in data.lines) ...[_text(line.name), _row(line.quantity, line.subtotal)],
    if (data.operatorName != null) _row('Kasir', data.operatorName!),
    if (data.successfulAt != null) _row('Berhasil', data.successfulAt!),
  ]);

  static Future<Uint8List> visit(VisitReceiptData data) => _document('BUKTI PEMBAYARAN VISIT', data.code, data.date, data.method, data.statusLabel, data.fee, [
    _row('Biaya', data.fee),
    if (data.paidAt != null) _row('Berhasil', data.paidAt!),
    _row('Operator', data.operatorName),
  ]);

  static Future<Uint8List> _document(String title, String code, String date, String method, String status, String total, List<pw.Widget> details) async {
    final pdf = pw.Document();
    pdf.addPage(pw.Page(
      pageFormat: PdfPageFormat(164.41, 280 + (details.length * 18), marginAll: 10),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
        pw.Text('POWER GYM', textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.Text(title, textAlign: pw.TextAlign.center, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.Divider(), _row('Kode', code), _row('Tanggal', date), ...details,
        pw.Divider(), _row('Total', total), _row('Metode', method), _row('Status', status), pw.Divider(),
        pw.Text(status == 'BERHASIL' ? 'Terima kasih.' : status, textAlign: pw.TextAlign.center, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ],
      ),
    ));
    return Uint8List.fromList(await pdf.save());
  }

  static pw.Widget _text(String value) => pw.Padding(padding: const pw.EdgeInsets.only(top: 4), child: pw.Text(value));
  static pw.Widget _row(String label, String value) => pw.Row(children: [pw.SizedBox(width: 55, child: pw.Text('$label:')), pw.Expanded(child: pw.Text(value, textAlign: pw.TextAlign.right))]);
}

class ReceiptEscPosRenderer {
  static List<int> membership(MembershipReceiptData d) => _build('NOTA PEMBAYARAN MEMBERSHIP', d.code, d.date, d.method, d.statusLabel, d.amount, [_line('Member', d.member), _line('Kode', d.memberCode), _line('Paket', d.packageName), if (d.duration != null) _line('Durasi', '${d.duration} bulan'), if (d.startDate != null || d.endDate != null) _line('Periode', '${d.startDate ?? '—'} - ${d.endDate ?? '—'}')]);
  static List<int> sales(SalesReceiptData d) => _build('NOTA PENJUALAN PRODUK', d.code, d.date, d.method, d.statusLabel, d.total, [for (final l in d.lines) ...[_safe(l.name), _line(l.quantity, l.subtotal)], if (d.operatorName != null) _line('Kasir', d.operatorName!), if (d.successfulAt != null) _line('Berhasil', d.successfulAt!)]);
  static List<int> visit(VisitReceiptData d) => _build('BUKTI PEMBAYARAN VISIT', d.code, d.date, d.method, d.statusLabel, d.fee, [_line('Biaya', d.fee), if (d.paidAt != null) _line('Berhasil', d.paidAt!), _line('Operator', d.operatorName)]);

  static List<int> _build(String title, String code, String date, String method, String status, String total, List<String> details) {
    final out = <int>[0x1B, 0x40, ..._center('POWER GYM'), ..._center(title), ..._line('Kode', code).codeUnits, ..._line('Tanggal', date).codeUnits, ...details.expand((s) => s.codeUnits), ..._line('Total', total).codeUnits, ..._line('Metode', method).codeUnits, ..._line('Status', status).codeUnits, ..._center(status == 'BERHASIL' ? 'Terima kasih.' : status), 0x0A, 0x0A, 0x0A];
    return out;
  }
  static String _safe(String value) => value.replaceAll(RegExp(r'[^\x20-\x7E]'), '?');
  static String _line(String label, String value) => '${_safe(label)}: ${_safe(value)}\n';
  static List<int> _center(String value) => [0x1B, 0x61, 0x01, ..._safe(value).codeUnits, 0x0A, 0x1B, 0x61, 0x00];
}
