import 'package:powergym_mobile/core/navigation/mobile_navigation.dart';

class MobileRouteAccess {
  const MobileRouteAccess({required this.path, required this.allowedRoles});

  final String path;
  final Set<MobileNavigationRole> allowedRoles;

  bool allows(MobileNavigationRole? role) =>
      role != null && allowedRoles.contains(role);
}

abstract final class MobileRouteRegistry {
  static const dashboard = MobileRouteAccess(
    path: '/dashboard',
    allowedRoles: {
      MobileNavigationRole.owner,
      MobileNavigationRole.admin,
      MobileNavigationRole.kasir,
    },
  );

  static const members = MobileRouteAccess(
    path: '/members',
    allowedRoles: {
      MobileNavigationRole.owner,
      MobileNavigationRole.admin,
      MobileNavigationRole.kasir,
    },
  );

  static const settings = MobileRouteAccess(
    path: '/settings',
    allowedRoles: {
      MobileNavigationRole.owner,
      MobileNavigationRole.admin,
      MobileNavigationRole.kasir,
    },
  );
  static const userManagement = MobileRouteAccess(
    path: '/users',
    allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
  );
  static const recycleBin = MobileRouteAccess(
    path: '/recycle-bin',
    allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
  );
  static const purchaseRequests = MobileRouteAccess(
    path: '/purchase-requests',
    allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
  );
  static const stockPurchases = MobileRouteAccess(
    path: '/stock-purchases',
    allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
  );
  static const stockPurchaseEdit = MobileRouteAccess(
    path: '/stock-purchases/edit',
    allowedRoles: {MobileNavigationRole.admin},
  );
  static const purchaseReceipts = MobileRouteAccess(
    path: '/purchase-receipts',
    allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
  );
  static const openingStock = MobileRouteAccess(
    path: '/opening-stock',
    allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
  );
  static const openingStockCreate = MobileRouteAccess(
    path: '/opening-stock/new',
    allowedRoles: {MobileNavigationRole.admin},
  );
  static const openingStockEdit = MobileRouteAccess(
    path: '/opening-stock/edit',
    allowedRoles: {MobileNavigationRole.admin},
  );

  static const categories = MobileRouteAccess(
    path: '/categories',
    allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
  );
  static const products = MobileRouteAccess(
    path: '/products',
    allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
  );
  static const memberships = MobileRouteAccess(
    path: '/memberships',
    allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
  );
  static const membershipTransactions = MobileRouteAccess(
    path: '/membership-transactions',
    allowedRoles: {MobileNavigationRole.kasir},
  );
  static const membershipPayments = MobileRouteAccess(
    path: '/membership-payments',
    allowedRoles: {MobileNavigationRole.kasir},
  );
  static const nfcDebugger = MobileRouteAccess(
    path: '/nfc-debugger',
    allowedRoles: {MobileNavigationRole.kasir},
  );
  static const rfidManagement = MobileRouteAccess(
    path: '/rfid-management',
    allowedRoles: {MobileNavigationRole.kasir},
  );
  static const memberCheckin = MobileRouteAccess(
    path: '/member-checkin',
    allowedRoles: {MobileNavigationRole.kasir},
  );
  static const memberCheckinHistory = MobileRouteAccess(
    path: '/member-checkin-history',
    allowedRoles: {MobileNavigationRole.kasir},
  );
  static const memberStatus = MobileRouteAccess(
    path: '/member-status',
    allowedRoles: {MobileNavigationRole.kasir},
  );
  static const visits = MobileRouteAccess(
    path: '/visits',
    allowedRoles: {MobileNavigationRole.kasir},
  );
  static const sales = MobileRouteAccess(
    path: '/sales',
    allowedRoles: {MobileNavigationRole.kasir},
  );
  static const suppliers = MobileRouteAccess(
    path: '/suppliers',
    allowedRoles: {MobileNavigationRole.owner, MobileNavigationRole.admin},
  );
  static const reports = MobileRouteAccess(
    path: '/reports',
    allowedRoles: {MobileNavigationRole.owner},
  );
  static const printerSettings = MobileRouteAccess(
    path: '/printer-settings',
    allowedRoles: {
      MobileNavigationRole.owner,
      MobileNavigationRole.admin,
      MobileNavigationRole.kasir,
    },
  );

  static const authenticatedRoutes = <MobileRouteAccess>[
    dashboard,
    members,
    categories,
    products,
    memberships,
    membershipTransactions,
    membershipPayments,
    nfcDebugger,
    rfidManagement,
    memberCheckin,
    memberCheckinHistory,
    memberStatus,
    visits,
    sales,
    suppliers,
    reports,
    printerSettings,
    settings,
    userManagement,
    recycleBin,
    purchaseRequests,
    stockPurchases,
    stockPurchaseEdit,
    purchaseReceipts,
    openingStock,
    openingStockCreate,
    openingStockEdit,
  ];

  static MobileRouteAccess? find(String location) {
    if (RegExp(r'^/stock-purchases/\d+/edit$').hasMatch(location)) {
      return stockPurchaseEdit;
    }
    if (location == '/opening-stock/new') return openingStockCreate;
    if (RegExp(r'^/opening-stock/\d+/edit$').hasMatch(location)) {
      return openingStockEdit;
    }
    return authenticatedRoutes
        .where(
          (route) =>
              route != openingStockCreate &&
              route != openingStockEdit &&
              (location == route.path || location.startsWith('${route.path}/')),
        )
        .fold<MobileRouteAccess?>(
          null,
          (current, route) =>
              current == null || route.path.length > current.path.length
              ? route
              : current,
        );
  }
}
