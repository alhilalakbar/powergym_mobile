import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:powergym_mobile/shared/transactions/receipt_data.dart';

class ReceiptPdfRenderer {
  static const double _paperWidth = 164.41;
  static const double _margin = 10;

  static Future<Uint8List> membership(MembershipReceiptData data) {
    return _document(
      title: 'NOTA PEMBAYARAN MEMBERSHIP',
      code: data.code,
      date: data.date,
      method: data.method,
      status: data.statusLabel,
      total: data.amount,
      details: [
        _row('Member', data.member),
        _row('Kode member', data.memberCode),
        _row('Paket', data.packageName),
        if (data.duration != null) _row('Durasi', '${data.duration} bulan'),
        if (data.startDate != null || data.endDate != null)
          _row('Periode', '${data.startDate ?? '-'} - ${data.endDate ?? '-'}'),
      ],
    );
  }

  static Future<Uint8List> sales(SalesReceiptData data) {
    return _document(
      title: 'NOTA PENJUALAN PRODUK',
      code: data.code,
      date: data.date,
      method: data.method,
      status: data.statusLabel,
      total: data.total,
      details: [
        for (final line in data.lines) ...[
          _productName(line.name),
          _productPrice(line.quantity, line.subtotal),
        ],
        if (data.operatorName != null) _row('Kasir', data.operatorName!),
      ],
      successAt: data.successfulAt,
    );
  }

  static Future<Uint8List> visit(VisitReceiptData data) {
    return _document(
      title: 'BUKTI PEMBAYARAN VISIT',
      code: data.code,
      date: data.date,
      method: data.method,
      status: data.statusLabel,
      total: data.fee,
      details: [_row('Biaya', data.fee), _row('Operator', data.operatorName)],
      successAt: data.paidAt,
    );
  }

  static Future<Uint8List> _document({
    required String title,
    required String code,
    required String date,
    required String method,
    required String status,
    required String total,
    required List<pw.Widget> details,
    String? successAt,
  }) async {
    final pdf = pw.Document();

    // Ruang tambahan membantu mencegah konten nota terpotong.
    final estimatedHeight = 230.0 + (details.length * 30.0);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          _paperWidth,
          estimatedHeight,
          marginAll: _margin,
        ),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Text(
              'POWER GYM',
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 3),
            pw.Text(
              title,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
            ),
            _divider(),
            _row('Kode', code),
            _row('Tanggal', date),
            _divider(),
            ...details,
            _divider(),
            pw.SizedBox(height: 2),
            _row('TOTAL', total, bold: true, fontSize: 10),
            pw.SizedBox(height: 3),
            _row('Metode', method),
            _row('Status', status, bold: true),
            if (successAt != null) _row('Berhasil', successAt),
            _divider(),
            pw.SizedBox(height: 4),
            pw.Text(
              status == 'BERHASIL'
                  ? 'Terima kasih atas kunjungan Anda.'
                  : status,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
          ],
        ),
      ),
    );

    return Uint8List.fromList(await pdf.save());
  }

  static pw.Widget _divider() {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Divider(thickness: 0.7, color: PdfColors.grey700),
    );
  }

  static pw.Widget _productName(String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 4, bottom: 1),
      child: pw.Text(
        value,
        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
      ),
    );
  }

  static pw.Widget _productPrice(String quantity, String subtotal) {
    const style = pw.TextStyle(fontSize: 8);

    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(child: pw.Text('$quantity :', style: style)),
          pw.SizedBox(width: 4),
          pw.Text(subtotal, textAlign: pw.TextAlign.right, style: style),
        ],
      ),
    );
  }

  static pw.Widget _row(
    String label,
    String value, {
    bool bold = false,
    double fontSize = 8,
  }) {
    final style = pw.TextStyle(
      fontSize: fontSize,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );

    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(width: 53, child: pw.Text('$label:', style: style)),
          pw.Expanded(
            child: pw.Text(value, textAlign: pw.TextAlign.right, style: style),
          ),
        ],
      ),
    );
  }
}

class ReceiptEscPosRenderer {
  static const int _lineWidth = 32;

  static const List<int> _initialize = [0x1B, 0x40];

  static const List<int> _left = [0x1B, 0x61, 0x00];

  static const List<int> _centerAlign = [0x1B, 0x61, 0x01];

  static const List<int> _boldOn = [0x1B, 0x45, 0x01];

  static const List<int> _boldOff = [0x1B, 0x45, 0x00];

  static const List<int> _normalSize = [0x1D, 0x21, 0x00];

  static const List<int> _doubleSize = [0x1D, 0x21, 0x11];

  static const List<int> _feed = [0x0A, 0x0A, 0x0A];

  static List<int> membership(MembershipReceiptData data) {
    return _build(
      title: 'NOTA PEMBAYARAN MEMBERSHIP',
      code: data.code,
      date: data.date,
      method: data.method,
      status: data.statusLabel,
      total: data.amount,
      details: [
        _line('Member', data.member),
        _line('Kode member', data.memberCode),
        _line('Paket', data.packageName),
        if (data.duration != null) _line('Durasi', '${data.duration} bulan'),
        if (data.startDate != null || data.endDate != null)
          _line('Periode', '${data.startDate ?? '-'} - ${data.endDate ?? '-'}'),
      ],
    );
  }

  static List<int> sales(SalesReceiptData data) {
    return _build(
      title: 'NOTA PENJUALAN PRODUK',
      code: data.code,
      date: data.date,
      method: data.method,
      status: data.statusLabel,
      total: data.total,
      details: [
        for (final line in data.lines) ...[
          _productName(line.name),
          _productPrice('${line.quantity} :', line.subtotal),
        ],
        if (data.operatorName != null) _line('Kasir', data.operatorName!),
      ],
      successAt: data.successfulAt,
    );
  }

  static List<int> visit(VisitReceiptData data) {
    return _build(
      title: 'BUKTI PEMBAYARAN VISIT',
      code: data.code,
      date: data.date,
      method: data.method,
      status: data.statusLabel,
      total: data.fee,
      details: [_line('Biaya', data.fee), _line('Operator', data.operatorName)],
      successAt: data.paidAt,
    );
  }

  static List<int> _build({
    required String title,
    required String code,
    required String date,
    required String method,
    required String status,
    required String total,
    required List<String> details,
    String? successAt,
  }) {
    final out = <int>[
      ..._initialize,

      ..._centerAlign,
      ..._boldOn,
      ..._doubleSize,
      ..._text('POWER GYM'),
      ..._normalSize,
      ..._boldOff,
      ..._center(title),
      ..._divider(),

      ..._left,
      ..._line('Kode', code).codeUnits,
      ..._line('Tanggal', date).codeUnits,
      ..._divider(),

      ...details.expand((detail) => detail.codeUnits),

      ..._divider(),

      ..._boldOn,
      ..._line('TOTAL', total).codeUnits,
      ..._boldOff,

      ..._divider(),

      ..._line('Metode', method).codeUnits,
      ..._line('Status', status).codeUnits,
      if (successAt != null) ..._line('Berhasil', successAt).codeUnits,

      ..._divider(),

      ..._center(
        status == 'BERHASIL' ? 'Terima kasih atas kunjungan Anda.' : status,
      ),
      ..._left,
      ..._feed,
    ];

    return out;
  }

  /// Mengganti karakter non-ASCII agar aman untuk code page printer umum.
  static String _safe(String value) {
    return value.replaceAll(RegExp(r'[^\x20-\x7E]'), '?');
  }

  /// Membagi teks menjadi baris dengan batas karakter printer.
  static List<String> _wrap(String value, {int width = _lineWidth}) {
    final safeValue = _safe(value.trim());
    if (safeValue.isEmpty) return [''];

    final safeWidth = width.clamp(1, _lineWidth).toInt();
    final words = safeValue.split(RegExp(r'\s+'));
    final lines = <String>[];
    var current = '';

    for (final word in words) {
      if (word.length > safeWidth) {
        if (current.isNotEmpty) {
          lines.add(current);
          current = '';
        }

        for (var start = 0; start < word.length; start += safeWidth) {
          final end = (start + safeWidth < word.length)
              ? start + safeWidth
              : word.length;
          final chunk = word.substring(start, end);

          if (end == word.length) {
            current = chunk;
          } else {
            lines.add(chunk);
          }
        }
        continue;
      }

      final candidate = current.isEmpty ? word : '$current $word';

      if (candidate.length > safeWidth) {
        if (current.isNotEmpty) lines.add(current);
        current = word;
      } else {
        current = candidate;
      }
    }

    if (current.isNotEmpty) lines.add(current);
    return lines;
  }

  static List<int> _text(String value) {
    return [..._wrap(value).join('\n').codeUnits, 0x0A];
  }

  static List<int> _center(String value) {
    return [..._centerAlign, ..._text(value), ..._left];
  }

  static List<int> _divider() {
    return [..._left, ...List<int>.filled(_lineWidth, 0x2D), 0x0A];
  }

  static String _line(String label, String value) {
    final safeLabel = _safe(label);
    final safeValue = _safe(value);

    final labelPrefix = '$safeLabel:';
    final valueWidth = (_lineWidth - labelPrefix.length - 1)
        .clamp(1, _lineWidth)
        .toInt();

    final valueLines = _wrap(safeValue, width: valueWidth);

    final firstLine = '$labelPrefix ${valueLines.first.padLeft(valueWidth)}';

    final continuationIndent = ' ' * (labelPrefix.length + 1);
    final continuationLines = valueLines
        .skip(1)
        .map((line) => '$continuationIndent$line');

    return '$firstLine\n${continuationLines.join('\n')}${continuationLines.isEmpty ? '' : '\n'}';
  }

  static String _productPrice(String quantity, String subtotal) {
    final left = _safe(quantity);
    final right = _safe(subtotal);

    if (left.length + right.length + 1 <= _lineWidth) {
      final spaces = _lineWidth - left.length - right.length;
      return '${left.padRight(left.length + spaces)}$right\n';
    }

    return '$left\n${_line('Subtotal', right)}';
  }

  static String _productName(String value) {
    return '${_wrap(value).join('\n')}\n';
  }
}
