import 'package:flutter_test/flutter_test.dart';
import 'package:powergym_mobile/features/membership_transactions/data/models/membership_transaction_models.dart';
import 'package:powergym_mobile/features/sales/data/models/sales_models.dart';
import 'package:powergym_mobile/features/visits/data/models/visit_models.dart';
import 'package:powergym_mobile/shared/transactions/receipt_data.dart';
import 'package:powergym_mobile/shared/transactions/receipt_renderers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ReceiptData standardization', () {
    test('membership keeps historical amount as a package line', () {
      final receipt = ReceiptData.membership(
        MembershipPaymentModel.fromJson({
          'id_pembayaran_membership': 1,
          'id_membership': 7,
          'id_pengguna': 2,
          'kode_pembayaran_membership': 'PM-001',
          'tanggal_pembayaran': '2026-12-01',
          'jumlah_pembayaran': '275000',
          'metode_pembayaran': 'tunai',
          'status_pembayaran': 'berhasil',
          'membership': {
            'id_membership': 7,
            'id_member': 3,
            'id_paket_membership': 4,
            'harga_paket_snapshot': '275000',
            'durasi_paket_snapshot': 3,
            'tanggal_mulai': '2026-12-01',
            'tanggal_berakhir': '2027-03-01',
            'status_membership': 'aktif',
            'paket': {
              'id_paket_membership': 4,
              'kode_paket_membership': 'PK-GOLD',
              'nama_paket_membership': 'Gold',
              'durasi': 3,
              'harga': '275000',
              'status_paket': 'aktif',
            },
            'member': {
              'id_member': 3,
              'kode_member': 'M-003',
              'nama_member': 'Ari',
              'tanggal_daftar': '2026-01-01',
              'status_member': 'aktif',
            },
          },
        }),
      );

      expect(receipt.lines, hasLength(1));
      expect(receipt.lines.single.name, 'Gold');
      expect(receipt.lines.single.subtotal, 'Rp275.000');
      expect(receipt.total, 'Rp275.000');
    });

    test('sales exposes quantity, unit price, and subtotal separately', () {
      final receipt = ReceiptData.sales(
        SaleModel.fromJson({
          'id_penjualan': 1,
          'kode_penjualan': 'PJ-001',
          'tanggal_penjualan': '2026-12-01T10:00:00Z',
          'total_harga': '50000',
          'metode_pembayaran': 'qris',
          'status_pembayaran': 'berhasil',
          'details': [
            {
              'id_detail_penjualan': 1,
              'id_produk': 8,
              'jumlah': 2,
              'harga_jual_satuan': '25000',
              'subtotal': '50000',
            },
          ],
        }),
      );

      expect(receipt.lines.single.quantity, '2');
      expect(receipt.lines.single.unitPrice, 'Rp25.000');
      expect(receipt.lines.single.subtotal, 'Rp50.000');
      expect(receipt.method, 'QRIS');
    });

    test('visit uses the backend fee and tolerates missing operator', () {
      final receipt = ReceiptData.visit(
        VisitModel.fromJson({
          'id_visit': 1,
          'kode_visit': 'V-001',
          'tanggal_kunjungan': '2026-12-01T10:00:00Z',
          'biaya_masuk': '15000',
          'metode_pembayaran': 'tunai',
          'status_pembayaran': 'berhasil',
        }),
      );

      expect(receipt.total, 'Rp15.000');
      expect(receipt.lines.single.subtotal, 'Rp15.000');
      expect(receipt.operatorName, isNull);
    });
  });

  test('PDF and ESC/POS renderers produce output for long content', () async {
    final data = ReceiptData(
      title: 'NOTA PENJUALAN PRODUK',
      code: 'PJ-LONG',
      date: '01-12-2026 - 17:00 WIB',
      total: 'Rp125.000',
      method: 'TUNAI',
      status: 'berhasil',
      lines: List.generate(
        12,
        (index) => ReceiptLine(
          name: 'Produk dengan nama yang cukup panjang $index',
          quantity: '2',
          unitPrice: 'Rp10.000',
          subtotal: 'Rp20.000',
        ),
      ),
    );

    final pdf = await ReceiptPdfRenderer.render(data);
    final escPos = await ReceiptEscPosRenderer.render(data);

    expect(pdf, isNotEmpty);
    expect(String.fromCharCodes(escPos), contains('PJ-LONG'));
    expect(String.fromCharCodes(escPos), contains('Terima kasih.'));
  });
}
