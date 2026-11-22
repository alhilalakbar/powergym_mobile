import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';

String reportLabel(String key) {
  const labels = <String, String>{
    'total_products': 'Total Produk',
    'total_units': 'Total Unit',
    'low_stock_products': 'Produk Stok Rendah',
    'out_of_stock_products': 'Produk Kehabisan Stok',
    'asset_value': 'Nilai Aset',
    'stock': 'Stok',
    'current_stock': 'Stok Saat Ini',
    'minimum_stock': 'Stok Minimum',
    'total_revenue': 'Total Pendapatan',
    'product_revenue': 'Pendapatan Produk',
    'membership_revenue': 'Pendapatan Keanggotaan',
    'visit_revenue': 'Pendapatan Kunjungan',
    'total_hpp': 'Total Harga Pokok Penjualan',
    'product_profit': 'Laba Produk',
    'total_transactions': 'Total Transaksi',
    'total_amount': 'Total Nominal',
    'amount': 'Nominal',
    'subtotal': 'Subtotal',
    'quantity': 'Kuantitas',
    'total_quantity': 'Total Kuantitas',
    'total_price': 'Total Harga',
    'total_harga': 'Total Harga',
    'payment_method': 'Metode Pembayaran',
    'method': 'Metode Pembayaran',
    'total_checkins': 'Total Kunjungan',
    'unique_members': 'Jumlah Member Unik',
    'total_members': 'Total Anggota',
    'active_members': 'Anggota Aktif',
    'expired_memberships': 'Keanggotaan Kedaluwarsa',
    'new_members': 'Anggota Baru',
    'renewals': 'Perpanjangan Keanggotaan',
    'daily': 'Harian',
    'busy_hours': 'Jam Tersibuk',
    'top_members': 'Member dengan Kunjungan Terbanyak',
    'total_visits': 'Total Kunjungan',
    'member_name': 'Nama Anggota',
    'member_code': 'Kode Anggota',
    'operator_name': 'Nama Operator',
    'rfid_uid': 'UID Kartu RFID',
    'date': 'Tanggal',
    'period': 'Periode',
    'hour': 'Jam',
    'category': 'Kategori',
    'status': 'Status',
    'percentage': 'Persentase',
    'percentage_change': 'Perubahan Persentase',
    'count': 'Jumlah',
    'average': 'Rata-rata',
    'total': 'Total',
    'name': 'Nama',
    'current': 'Periode Saat Ini',
    'previous': 'Periode Sebelumnya',
    'difference': 'Selisih',
    'direction': 'Arah Perubahan',
    'successful_transactions': 'Transaksi Berhasil',
    'exported_at': 'Waktu Ekspor',
    'harga_paket_snapshot': 'Harga Paket Saat Pendaftaran',
    'durasi_paket_snapshot': 'Durasi Paket Saat Pendaftaran',
    'jumlah_pembayaran': 'Jumlah Pembayaran',
    'waktu_pembayaran_berhasil': 'Waktu Pembayaran Berhasil',
  };
  final normalized = key.toLowerCase();
  return labels[normalized] ?? _titleCase(normalized.replaceAll('_', ' '));
}

String reportStatusLabel(Object? value) {
  final normalized = '${value ?? ''}'.trim().toLowerCase();
  const labels = <String, String>{
    'pending': 'Menunggu',
    'berhasil': 'Berhasil',
    'dibatalkan': 'Dibatalkan',
    'cancelled': 'Dibatalkan',
    'canceled': 'Dibatalkan',
    'active': 'Aktif',
    'aktif': 'Aktif',
    'inactive': 'Nonaktif',
    'nonaktif': 'Nonaktif',
    'paid': 'Lunas',
    'unpaid': 'Belum Lunas',
    'lunas': 'Lunas',
    'belum_lunas': 'Belum Lunas',
    'draft': 'Draf',
    'ordered': 'Dipesan',
    'dipesan': 'Dipesan',
    'belum_diterima': 'Belum Diterima',
    'diterima_sebagian': 'Diterima Sebagian',
    'selesai_diterima': 'Selesai Diterima',
    'naik': 'Naik',
    'turun': 'Turun',
    'tetap': 'Tetap',
  };
  return labels[normalized] ?? _titleCase(normalized.replaceAll('_', ' '));
}

String reportPaymentMethodLabel(Object? value) {
  final normalized = '${value ?? ''}'.trim().toLowerCase();
  const labels = <String, String>{
    'tunai': 'Tunai',
    'cash': 'Tunai',
    'qris': 'QRIS',
    'transfer': 'Transfer',
    'bank_transfer': 'Transfer Bank',
    'debit': 'Kartu Debit',
    'credit': 'Kartu Kredit',
  };
  return labels[normalized] ?? _titleCase(normalized.replaceAll('_', ' '));
}

String reportModuleLabel(Object? value) {
  final normalized = '${value ?? ''}'.trim().toLowerCase();
  const labels = <String, String>{
    'inventory': 'Inventaris',
    'checkin': 'Check-in',
    'checkins': 'Check-in',
    'membership': 'Keanggotaan',
    'sales': 'Penjualan',
    'product': 'Penjualan',
    'visit': 'Kunjungan Non-member',
    'visits': 'Kunjungan Non-member',
    'purchasing': 'Pembelian',
  };
  return labels[normalized] ?? _titleCase(normalized.replaceAll('_', ' '));
}

String formatReportValue(String key, Object? value) {
  if (value == null) return '—';
  final normalized = key.toLowerCase();
  if (_dateTimeKeys.contains(normalized)) {
    return formatMobileDateTime(value.toString());
  }
  if (_dateKeys.contains(normalized)) {
    return formatMobileDate(value.toString());
  }
  if (_statusKeys.contains(normalized)) return reportStatusLabel(value);
  if (_methodKeys.contains(normalized)) return reportPaymentMethodLabel(value);
  if (_moduleKeys.contains(normalized)) return reportModuleLabel(value);
  if (_currencyKeys.contains(normalized)) return formatMobileCurrency(value);
  if (_percentageKeys.contains(normalized) ||
      normalized.contains('percentage') ||
      normalized.endsWith('_rate')) {
    return formatMobilePercentage(value);
  }
  if (_quantityKeys.contains(normalized) ||
      normalized.contains('quantity') ||
      normalized.contains('total_units') ||
      normalized.contains('jumlah_barang')) {
    return formatMobileQuantity(value);
  }
  if (value is num) return formatMobileNumber(value);
  return value.toString().replaceAll('_', ' ');
}

const _currencyKeys = <String>{
  'asset_value',
  'total_revenue',
  'product_revenue',
  'membership_revenue',
  'visit_revenue',
  'total_hpp',
  'product_profit',
  'amount',
  'total_amount',
  'subtotal',
  'total_price',
  'total_harga',
  'harga',
  'price',
  'current',
  'previous',
  'difference',
  'revenue',
  'hpp',
  'profit',
  'harga_paket_snapshot',
  'jumlah_pembayaran',
};

const _percentageKeys = <String>{'percentage', 'percentage_change'};
const _quantityKeys = <String>{
  'quantity',
  'total_quantity',
  'units_sold',
  'durasi_paket_snapshot',
};
const _dateKeys = <String>{
  'date',
  'period_start',
  'period_end',
  'tanggal_mulai',
  'tanggal_berakhir',
};
const _dateTimeKeys = <String>{
  'paid_at',
  'exported_at',
  'created_at',
  'waktu_pembayaran_berhasil',
};
const _statusKeys = <String>{
  'status',
  'status_member',
  'status_membership',
  'status_pembayaran',
  'status_pembelian',
  'status_penerimaan',
  'direction',
};
const _methodKeys = <String>{'method', 'payment_method', 'metode_pembayaran'};
const _moduleKeys = <String>{'module', 'category'};

String _titleCase(String value) => value
    .split(' ')
    .where((word) => word.isNotEmpty)
    .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
    .join(' ');
