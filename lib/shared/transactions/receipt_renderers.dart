import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:powergym_mobile/shared/transactions/receipt_data.dart';

class ReceiptPdfRenderer {
  static const double _pageWidth = 164.41;
  static const double _margin = 10;

  static Future<Uint8List> render(
    ReceiptData data, {
    String? copyLabel,
  }) async {
    pw.MemoryImage? logo;
    try {
      final logoData = await rootBundle.load(
        'assets/images/power_gym_receipt_logo.png',
      );
      logo = pw.MemoryImage(logoData.buffer.asUint8List());
    } catch (_) {
    }
    final pdf = pw.Document();
    final contentWidth = _pageWidth - (_margin * 2);
    final pageHeight = _pageHeight(data, contentWidth);
    final status = data.statusLabel;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          _pageWidth,
          pageHeight,
          marginAll: _margin,
        ),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Center(
              child: logo != null
                  ? pw.Image(
                      logo,
                      width: 76,
                      height: 76,
                      fit: pw.BoxFit.contain,
                    )
                  : pw.Text(
                      'POWER GYM',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
            ),
            pw.Text(
              copyLabel ?? data.title,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Divider(),
            _row('Kode', data.code),
            _row('Tanggal', data.date),
            if (data.member != null) _row('Member', data.member!),
            if (data.memberCode != null)
              _row('Kode member', data.memberCode!),
            if (data.operatorName != null)
              _row('Operator', data.operatorName!),
            if (data.packageName != null)
              _row('Paket', data.packageName!),
            if (data.duration != null && data.durationUnit != null)
              _row(
                'Durasi',
                '${data.duration} ${_durationUnitLabel(data.durationUnit!)}',
              ),
            if (data.membershipPeriod != null)
              _row(
                'Periode',
                '${data.membershipPeriod!.startDate ?? '-'} - '
                    '${data.membershipPeriod!.endDate ?? '-'}',
              ),
            for (final line in data.lines) ...[
              pw.SizedBox(height: 4),
              pw.Text(line.name),
              _itemRow(line),
            ],
            pw.Divider(),
            _row('Total', data.total),
            _row('Metode', data.method),
            _row('Status', status),
            if (data.successfulAt != null)
              _row('Berhasil', data.successfulAt!),
            pw.Divider(),
            pw.Text(
              status == 'BERHASIL' ? 'Terima kasih.' : status,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),
      ),
    );

    return Uint8List.fromList(await pdf.save());
  }

  static double _pageHeight(ReceiptData data, double contentWidth) {
    final rowValueWidth = contentWidth - 55;
    double height = 76.0;
    height += _ReceiptLayoutMetrics.lineHeight(
      fontSize: _ReceiptLayoutMetrics.titleFontSize,
      bold: true,
    );
    height += _dividerHeight;
    height += _rowHeight('Kode', data.code, rowValueWidth);
    height += _rowHeight('Tanggal', data.date, rowValueWidth);

    if (data.member != null) {
      height += _rowHeight('Member', data.member!, rowValueWidth);
    }
    if (data.memberCode != null) {
      height += _rowHeight('Kode member', data.memberCode!, rowValueWidth);
    }
    if (data.operatorName != null) {
      height += _rowHeight('Operator', data.operatorName!, rowValueWidth);
    }
    if (data.packageName != null) {
      height += _rowHeight('Paket', data.packageName!, rowValueWidth);
    }
    if (data.duration != null && data.durationUnit != null) {
      height += _rowHeight(
        'Durasi',
        '${data.duration} ${_durationUnitLabel(data.durationUnit!)}',
        rowValueWidth,
      );
    }
    if (data.membershipPeriod != null) {
      height += _rowHeight(
        'Periode',
        '${data.membershipPeriod!.startDate ?? '-'} - '
            '${data.membershipPeriod!.endDate ?? '-'}',
        rowValueWidth,
      );
    }

    for (final line in data.lines) {
      height +=
          _itemNamePadding +
          _wrappedHeight(line.name, contentWidth, bold: false);
      final detailHeight = _wrappedHeight(
        '${line.quantity} x ${line.unitPrice}',
        contentWidth - _subtotalReserve,
      );
      final subtotalHeight = _wrappedHeight(
        line.subtotal,
        _subtotalReserve,
      );
      height += detailHeight > subtotalHeight
          ? detailHeight
          : subtotalHeight;
    }

    height += _dividerHeight;
    height += _rowHeight('Total', data.total, rowValueWidth);
    height += _rowHeight('Metode', data.method, rowValueWidth);
    height += _rowHeight('Status', data.statusLabel, rowValueWidth);
    if (data.successfulAt != null) {
      height += _rowHeight('Berhasil', data.successfulAt!, rowValueWidth);
    }
    height += _dividerHeight + _ReceiptLayoutMetrics.lineHeight() + 10;
    return height + _pageSafetyBuffer + (_margin * 2);
  }

  static const double _dividerHeight = 12;
  static const double _itemNamePadding = 4;
  static const double _subtotalReserve = 55;
  static const double _pageSafetyBuffer = 12;

  static double _rowHeight(String label, String value, double valueWidth) {
    const labelWidth = 55.0;
    final labelLines = _ReceiptLayoutMetrics.wrappedLineCount(
      '$label:',
      labelWidth,
    );
    final valueLines = _ReceiptLayoutMetrics.wrappedLineCount(
      value,
      valueWidth,
    );
    return _maxLineCount(labelLines, valueLines) *
        _ReceiptLayoutMetrics.lineHeight();
  }

  static double _wrappedHeight(
    String value,
    double width, {
    bool bold = false,
  }) =>
      _ReceiptLayoutMetrics.wrappedLineCount(
        value,
        width,
        bold: bold,
      ) *
      _ReceiptLayoutMetrics.lineHeight(bold: bold);

  static int _maxLineCount(int first, int second) =>
      first > second ? first : second;

  static pw.Widget _itemRow(ReceiptLine line) => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Expanded(
        child: pw.Text('${line.quantity} x ${line.unitPrice}'),
      ),
      pw.SizedBox(width: 4),
      pw.Text(line.subtotal, textAlign: pw.TextAlign.right),
    ],
  );

  static pw.Widget _row(String label, String value) => pw.Row(
    children: [
      pw.SizedBox(width: 55, child: pw.Text('$label:')),
      pw.Expanded(child: pw.Text(value, textAlign: pw.TextAlign.right)),
    ],
  );

  static String _durationUnitLabel(MembershipDurationUnit unit) =>
      switch (unit) {
        MembershipDurationUnit.month => 'bulan',
      };
}

class _ReceiptLayoutMetrics {
  _ReceiptLayoutMetrics._();

  static final PdfDocument _metricsDocument = PdfDocument();
  static final PdfFont _regular = PdfFont.helvetica(_metricsDocument);
  static final PdfFont _bold = PdfFont.helveticaBold(_metricsDocument);

  static const double regularFontSize = 12;
  static const double titleFontSize = 12;

  static double width(
    String value, {
    double fontSize = regularFontSize,
    bool bold = false,
  }) {
    final font = bold ? _bold : _regular;
    return font.stringMetrics(value).advanceWidth * fontSize;
  }

  static double lineHeight({
    double fontSize = regularFontSize,
    bool bold = false,
  }) {
    final font = bold ? _bold : _regular;
    return font.emptyLineHeight * fontSize;
  }

  static int wrappedLineCount(
    String value,
    double maxWidth, {
    double fontSize = regularFontSize,
    bool bold = false,
  }) =>
      wrap(value, maxWidth, fontSize: fontSize, bold: bold).length;

  static List<String> wrap(
    String value,
    double maxWidth, {
    double fontSize = regularFontSize,
    bool bold = false,
  }) {
    final normalized = value.trim();
    if (normalized.isEmpty) return const [''];
    if (maxWidth <= 0) return [normalized];

    final result = <String>[];
    var current = '';

    for (final word in normalized.split(RegExp(r'\s+'))) {
      if (width(word, fontSize: fontSize, bold: bold) > maxWidth) {
        if (current.isNotEmpty) {
          result.add(current);
          current = '';
        }

        for (var offset = 0; offset < word.length;) {
          var end = offset + 1;
          while (end <= word.length &&
              width(
                    word.substring(offset, end),
                    fontSize: fontSize,
                    bold: bold,
                  ) <=
                  maxWidth) {
            end++;
          }
          final splitEnd = end - 1;
          if (splitEnd <= offset) {
            result.add(word.substring(offset, offset + 1));
            offset++;
          } else {
            result.add(word.substring(offset, splitEnd));
            offset = splitEnd;
          }
        }
        continue;
      }

      final candidate = current.isEmpty ? word : '$current $word';
      if (width(candidate, fontSize: fontSize, bold: bold) > maxWidth &&
          current.isNotEmpty) {
        result.add(current);
        current = word;
      } else {
        current = candidate;
      }
    }

    if (current.isNotEmpty) result.add(current);
    return result.isEmpty ? const [''] : result;
  }
}


class ReceiptEscPosRenderer {
  static const int _lineWidth = 32;
  static const String _logoAssetPath =
      'assets/images/power_gym_receipt_logo.png';

  static const List<int> _initialize = [0x1B, 0x40];
  static const List<int> _left = [0x1B, 0x61, 0x00];
  static const List<int> _center = [0x1B, 0x61, 0x01];
  static const List<int> _boldOn = [0x1B, 0x45, 0x01];
  static const List<int> _boldOff = [0x1B, 0x45, 0x00];
  static const List<int> _feed = [0x0A, 0x0A, 0x0A];

  static Future<List<int>> render(
    ReceiptData data, {
    String? copyLabel,
  }) async {
    final out = <int>[..._initialize];
    out.addAll(await _logoBytes());
    out.addAll(_centerText(copyLabel ?? data.title));
    out.addAll(_divider());
    out.addAll(_left);
    out.addAll(_line('Kode', data.code));
    out.addAll(_line('Tanggal', data.date));

    if (data.member != null) {
      out.addAll(_line('Member', data.member!));
    }
    if (data.memberCode != null) {
      out.addAll(_line('Kode member', data.memberCode!));
    }
    if (data.operatorName != null) {
      out.addAll(_line('Operator', data.operatorName!));
    }
    if (data.packageName != null) {
      out.addAll(_line('Paket', data.packageName!));
    }
    if (data.duration != null && data.durationUnit != null) {
      out.addAll(
        _line(
          'Durasi',
          '${data.duration} ${_durationUnitLabel(data.durationUnit!)}',
        ),
      );
    }
    if (data.membershipPeriod != null) {
      out.addAll(
        _line(
          'Periode',
          '${data.membershipPeriod!.startDate ?? '-'} - '
              '${data.membershipPeriod!.endDate ?? '-'}',
        ),
      );
    }

    out.addAll(_divider());
    for (final line in data.lines) {
      out.addAll(_productName(line.name));
      out.addAll(
        _productLine(
          '${line.quantity} x ${line.unitPrice}',
          line.subtotal,
        ),
      );
    }
    out.addAll(_divider());
    out.addAll(_boldOn);
    out.addAll(_line('TOTAL', data.total));
    out.addAll(_boldOff);
    out.addAll(_line('Metode', data.method));
    out.addAll(_line('Status', data.statusLabel));
    if (data.successfulAt != null) {
      out.addAll(_line('Berhasil', data.successfulAt!));
    }
    out.addAll(_divider());
    out.addAll(
      _centerText(
        data.statusLabel == 'BERHASIL'
            ? 'Terima kasih.'
            : data.statusLabel,
      ),
    );
    out.addAll(_left);
    out.addAll(_feed);
    return out;
  }

  static Future<List<int>> _logoBytes() async {
    try {
      final asset = await rootBundle.load(_logoAssetPath);
      final codec = await ui.instantiateImageCodec(
        asset.buffer.asUint8List(),
        targetWidth: 180,
      );

      try {
        final frame = await codec.getNextFrame();
        final image = frame.image;

        try {
          final data = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          if (data == null) return const [];

          final width = image.width;
          final height = image.height;
          final rowBytes = (width + 7) ~/ 8;
          final pixels = data.buffer.asUint8List(
            data.offsetInBytes,
            data.lengthInBytes,
          );
          final raster = List<int>.filled(rowBytes * height, 0);

          for (var y = 0; y < height; y++) {
            for (var x = 0; x < width; x++) {
              final index = (y * width + x) * 4;
              final alpha = pixels[index + 3];
              final luminance =
                  ((pixels[index] * 299 +
                              pixels[index + 1] * 587 +
                              pixels[index + 2] * 114) ~/
                          1000 *
                          alpha +
                      255 * (255 - alpha)) ~/
                  255;

              if (luminance < 180) {
                raster[y * rowBytes + x ~/ 8] |= 1 << (7 - x % 8);
              }
            }
          }

          return [
            ..._center,
            0x1D,
            0x76,
            0x30,
            0x00,
            rowBytes & 0xFF,
            rowBytes >> 8,
            height & 0xFF,
            height >> 8,
            ...raster,
            ..._left,
            0x0A,
          ];
        } finally {
          image.dispose();
        }
      } finally {
        codec.dispose();
      }
    } catch (_) {
      return _centerText('POWER GYM');
    }
  }

  static int effectiveColumns({bool doubleWidth = false}) =>
      doubleWidth ? _lineWidth ~/ 2 : _lineWidth;

  static String _safe(String value) =>
      value.replaceAll('×', 'x').replaceAll(RegExp(r'[^\x20-\x7E]'), '?');

  static List<String> _wrap(
    String value, {
    int width = _lineWidth,
  }) {
    final safe = _safe(value.trim());
    if (safe.isEmpty) return const [''];

    final lines = <String>[];
    var current = '';

    for (final word in safe.split(RegExp(r'\s+'))) {
      if (word.length > width) {
        if (current.isNotEmpty) {
          lines.add(current);
          current = '';
        }
        for (var start = 0; start < word.length; start += width) {
          final end = (start + width < word.length)
              ? start + width
              : word.length;
          if (end == word.length) {
            current = word.substring(start, end);
          } else {
            lines.add(word.substring(start, end));
          }
        }
        continue;
      }

      final candidate = current.isEmpty ? word : '$current $word';
      if (candidate.length > width && current.isNotEmpty) {
        lines.add(current);
        current = word;
      } else {
        current = candidate;
      }
    }

    if (current.isNotEmpty) lines.add(current);
    return lines.isEmpty ? const [''] : lines;
  }

  static List<int> _text(String value) => [
    ..._wrap(value).join('\n').codeUnits,
    0x0A,
  ];

  static List<int> _centerText(String value) => [
    ..._center,
    ..._text(value),
    ..._left,
  ];

  static List<int> _divider() => [
    ..._left,
    ...List<int>.filled(_lineWidth, 0x2D),
    0x0A,
  ];

  static List<int> _line(String label, String value) {
    final safeLabel = _safe(label);
    final safeValue = _safe(value);
    final prefix = '$safeLabel:';
    final valueWidth = _lineWidth - prefix.length - 1;
    final values = _wrap(safeValue, width: valueWidth);
    final lines = <String>[
      '$prefix ${values.first.padLeft(valueWidth)}',
      ...values.skip(1).map((line) => '${' ' * (prefix.length + 1)}$line'),
    ];
    return [...lines.join('\n').codeUnits, 0x0A];
  }

  static List<int> _productName(String value) => [
    ..._wrap(_safe(value)).join('\n').codeUnits,
    0x0A,
  ];

  static List<int> _productLine(String left, String right) {
    final safeLeft = _safe(left);
    final safeRight = _safe(right);
    if (safeLeft.length + safeRight.length + 1 <= _lineWidth) {
      final spaces = _lineWidth - safeLeft.length - safeRight.length;
      return '${safeLeft.padRight(safeLeft.length + spaces)}$safeRight\n'
          .codeUnits;
    }
    return [...safeLeft.codeUnits, 0x0A, ..._line('Subtotal', safeRight)];
  }

  static String _durationUnitLabel(MembershipDurationUnit unit) =>
      switch (unit) {
        MembershipDurationUnit.month => 'bulan',
      };
}