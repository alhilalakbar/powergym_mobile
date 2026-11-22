import 'package:flutter_test/flutter_test.dart';

import 'package:powergym_mobile/features/dashboard/data/models/dashboard_models.dart';

void main() {
  Map<String, dynamic> payload(Map<String, dynamic> kpis) => {
    'role': 'Owner',
    'period': {
      'type': 'today',
      'start': '2026-11-22',
      'end': '2026-11-22',
      'timezone': 'Asia/Jakarta',
    },
    'kpis': kpis,
    'alerts': const [],
  };

  test('formats available purchase expense amount', () {
    final data = DashboardData.fromJson(
      payload({
        'purchase_expense': {
          'available': true,
          'amount': '3875000.00',
          'label': 'Pengeluaran pembelian',
        },
      }),
    );

    expect(data.purchaseExpenseAvailable, isTrue);
    expect(data.purchaseExpenseAmount, 'Rp3.875.000');
  });

  test('keeps zero as Rp0 and null as dash', () {
    final zero = DashboardData.fromJson(
      payload({
        'purchase_expense': {'available': true, 'amount': '0.00'},
      }),
    );
    final missing = DashboardData.fromJson(
      payload({
        'purchase_expense': {'available': true, 'amount': null},
      }),
    );

    expect(zero.purchaseExpenseAmount, 'Rp0');
    expect(missing.purchaseExpenseAmount, '—');
  });

  test('reports unavailable purchase expense when the KPI is absent', () {
    final data = DashboardData.fromJson(payload(const {}));

    expect(data.purchaseExpenseAvailable, isFalse);
    expect(data.purchaseExpenseLabel, 'Belum tersedia');
    expect(data.purchaseExpenseAmount, '—');
  });
}
