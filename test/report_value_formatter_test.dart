import 'package:flutter_test/flutter_test.dart';

import 'package:powergym_mobile/features/reports/presentation/formatters/report_value_formatter.dart';

void main() {
  test('formats report labels, statuses, methods, and values', () {
    expect(reportLabel('total_revenue'), 'Total Pendapatan');
    expect(reportLabel('total_members'), 'Total Anggota');
    expect(reportLabel('active_members'), 'Anggota Aktif');
    expect(reportLabel('expired_memberships'), 'Keanggotaan Kedaluwarsa');
    expect(reportLabel('new_members'), 'Anggota Baru');
    expect(reportLabel('renewals'), 'Perpanjangan Keanggotaan');
    expect(reportStatusLabel('belum_diterima'), 'Belum Diterima');
    expect(reportPaymentMethodLabel('bank_transfer'), 'Transfer Bank');
    expect(reportModuleLabel('visits'), 'Kunjungan Non-member');
    expect(formatReportValue('total_revenue', '1250000'), 'Rp1.250.000');
    expect(formatReportValue('percentage_change', 85.5), '85,5%');
    expect(formatReportValue('total_units', 1250), '1.250');
    expect(formatReportValue('tanggal_mulai', '2026-11-22'), '22-11-2026');
  });

  test('uses a neutral fallback for null report values', () {
    expect(formatReportValue('total_revenue', null), '—');
    expect(reportStatusLabel(null), '');
  });
}
