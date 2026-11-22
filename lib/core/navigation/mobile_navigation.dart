import 'package:flutter/material.dart';

import 'package:powergym_mobile/features/authentication/domain/auth_user.dart';

enum MobileNavigationRole { owner, admin, kasir }

enum MobileNavigationKey {
  dashboard,
  members,
  categories,
  products,
  suppliers,
  memberships,
  membershipPayments,
  nfcDebugger,
  rfidManagement,
  memberCheckin,
  memberCheckinHistory,
  memberStatus,
  visits,
  sales,
  userManagement,
  recycleBin,
  purchaseRequests,
  stockPurchases,
  purchaseReceipts,
  openingStock,
  reports,
  settings,
}

class MobileNavigationItem {
  const MobileNavigationItem({
    required this.key,
    required this.label,
    required this.icon,
    required this.routePath,
    required this.allowedRoles,
    required this.group,
    this.isImplemented = true,
  });

  final MobileNavigationKey key;
  final String label;
  final IconData icon;
  final String routePath;
  final Set<MobileNavigationRole> allowedRoles;
  final String group;
  final bool isImplemented;

  bool isAllowedFor(AuthUser user) {
    final role = MobileNavigationRoleMapper.fromUser(user);
    return role != null && allowedRoles.contains(role);
  }
}

abstract final class MobileNavigationRoleMapper {
  static MobileNavigationRole? fromUser(AuthUser user) =>
      fromName(user.roleName);

  static MobileNavigationRole? fromName(String roleName) => switch (roleName) {
    'Owner' => MobileNavigationRole.owner,
    'Admin' => MobileNavigationRole.admin,
    'Kasir' => MobileNavigationRole.kasir,
    _ => null,
  };
}

abstract final class MobileNavigationRegistry {
  static const authenticatedItems = <MobileNavigationItem>[
    MobileNavigationItem(
      key: MobileNavigationKey.dashboard,
      label: 'Dashboard',
      icon: Icons.grid_view_rounded,
      routePath: '/dashboard',
      allowedRoles: {
        MobileNavigationRole.owner,
        MobileNavigationRole.admin,
        MobileNavigationRole.kasir,
      },
      group: 'Workspace',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.members,
      label: 'Member',
      icon: Icons.people_outline_rounded,
      routePath: '/members',
      allowedRoles: {
        MobileNavigationRole.owner,
        MobileNavigationRole.admin,
        MobileNavigationRole.kasir,
      },
      group: 'Master Data',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.categories,
      label: 'Kategori Produk',
      icon: Icons.category_outlined,
      routePath: '/categories',
      allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
      group: 'Master Data',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.products,
      label: 'Produk',
      icon: Icons.inventory_2_outlined,
      routePath: '/products',
      allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
      group: 'Master Data',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.suppliers,
      label: 'Supplier',
      icon: Icons.local_shipping_outlined,
      routePath: '/suppliers',
      allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
      group: 'Master Data',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.memberships,
      label: 'Paket Membership',
      icon: Icons.card_membership_outlined,
      routePath: '/memberships',
      allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
      group: 'Membership',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.membershipPayments,
      label: 'Pembayaran Membership',
      icon: Icons.payments_outlined,
      routePath: '/membership-payments',
      allowedRoles: {MobileNavigationRole.kasir},
      group: 'Membership',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.rfidManagement,
      label: 'Manajemen RFID',
      icon: Icons.nfc_outlined,
      routePath: '/rfid-management',
      allowedRoles: {MobileNavigationRole.kasir},
      group: 'Transaksi',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.memberCheckin,
      label: 'Check-in Member',
      icon: Icons.login_rounded,
      routePath: '/member-checkin',
      allowedRoles: {MobileNavigationRole.kasir},
      group: 'Transaksi',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.memberCheckinHistory,
      label: 'Riwayat Check-in',
      icon: Icons.history,
      routePath: '/member-checkin-history',
      allowedRoles: {MobileNavigationRole.kasir},
      group: 'Transaksi',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.memberStatus,
      label: 'Cek Status Member',
      icon: Icons.verified_user_outlined,
      routePath: '/member-status',
      allowedRoles: {MobileNavigationRole.kasir},
      group: 'Transaksi',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.visits,
      label: 'Kunjungan Non-member',
      icon: Icons.directions_walk_outlined,
      routePath: '/visits',
      allowedRoles: {MobileNavigationRole.kasir},
      group: 'Transaksi',
    ),
    /*
  MobileNavigationItem(
      key: MobileNavigationKey.nfcDebugger,
      label: 'NFC Debugger',
      icon: Icons.nfc_outlined,
      routePath: '/nfc-debugger',
      allowedRoles: {MobileNavigationRole.kasir},
      group: 'Tools',
    ), 
*/
    // Aktifkan kembali dengan menghapus komentar saat debugging NFC.
    MobileNavigationItem(
      key: MobileNavigationKey.sales,
      label: 'Penjualan Barang',
      icon: Icons.point_of_sale_outlined,
      routePath: '/sales',
      allowedRoles: {MobileNavigationRole.kasir},
      group: 'Transaksi',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.userManagement,
      label: 'Manajemen Pengguna',
      icon: Icons.manage_accounts_outlined,
      routePath: '/users',
      allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
      group: 'Account',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.recycleBin,
      label: 'Recycle Bin',
      icon: Icons.restore_from_trash_outlined,
      routePath: '/recycle-bin',
      allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
      group: 'Account',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.purchaseRequests,
      label: 'Permintaan Pembelian',
      icon: Icons.request_quote_outlined,
      routePath: '/purchase-requests',
      allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
      group: 'Pengadaan',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.stockPurchases,
      label: 'Pembelian Stok',
      icon: Icons.inventory_outlined,
      routePath: '/stock-purchases',
      allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
      group: 'Pengadaan',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.purchaseReceipts,
      label: 'Riwayat Penerimaan',
      icon: Icons.fact_check_outlined,
      routePath: '/purchase-receipts',
      allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
      group: 'Pengadaan',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.openingStock,
      label: 'Stok Awal',
      icon: Icons.inventory_2_outlined,
      routePath: '/opening-stock',
      allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
      group: 'Pengadaan',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.settings,
      label: 'Pengaturan',
      icon: Icons.settings_outlined,
      routePath: '/settings',
      allowedRoles: {
        MobileNavigationRole.owner,
        MobileNavigationRole.admin,
        MobileNavigationRole.kasir,
      },
      group: 'Account',
    ),
    MobileNavigationItem(
      key: MobileNavigationKey.reports,
      label: 'Laporan',
      icon: Icons.assessment_outlined,
      routePath: '/reports',
      allowedRoles: {MobileNavigationRole.owner},
      group: 'Laporan',
    ),
  ];

  static List<MobileNavigationItem> forUser(AuthUser user) => authenticatedItems
      .where((item) => item.isImplemented && item.isAllowedFor(user))
      .toList(growable: false);
}
