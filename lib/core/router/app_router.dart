import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_state.dart';
import 'package:powergym_mobile/features/authentication/presentation/pages/login_page.dart';
import 'package:powergym_mobile/features/authentication/presentation/pages/mandatory_password_change_page.dart';
import 'package:powergym_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:powergym_mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:powergym_mobile/features/members/presentation/pages/members_page.dart';
import 'package:powergym_mobile/features/members/presentation/pages/member_detail_page.dart';
import 'package:powergym_mobile/features/members/presentation/pages/member_form_page.dart';
import 'package:powergym_mobile/features/members/data/models/member_models.dart';
import 'package:powergym_mobile/features/categories/presentation/pages/categories_page.dart';
import 'package:powergym_mobile/features/suppliers/presentation/pages/suppliers_page.dart';
import 'package:powergym_mobile/features/suppliers/presentation/pages/supplier_form_page.dart';
import 'package:powergym_mobile/features/suppliers/presentation/pages/supplier_detail_page.dart';
import 'package:powergym_mobile/features/categories/presentation/pages/category_form_page.dart';
import 'package:powergym_mobile/features/categories/presentation/pages/category_detail_page.dart';
import 'package:powergym_mobile/features/categories/data/models/category_model.dart';
import 'package:powergym_mobile/features/suppliers/data/models/supplier_model.dart';
import 'package:powergym_mobile/features/packages/data/models/membership_package_model.dart';
import 'package:powergym_mobile/features/products/data/models/product_model.dart';
import 'package:powergym_mobile/features/packages/presentation/pages/packages_page.dart';
import 'package:powergym_mobile/features/products/presentation/pages/products_page.dart';
import 'package:powergym_mobile/features/packages/presentation/pages/package_form_page.dart';
import 'package:powergym_mobile/features/products/presentation/pages/product_form_page.dart';
import 'package:powergym_mobile/features/packages/presentation/pages/package_detail_page.dart';
import 'package:powergym_mobile/features/products/presentation/pages/product_detail_page.dart';
import 'package:powergym_mobile/features/membership_transactions/presentation/pages/membership_transactions_page.dart';
import 'package:powergym_mobile/features/membership_transactions/presentation/pages/membership_payments_page.dart';
import 'package:powergym_mobile/features/membership_transactions/presentation/pages/membership_transaction_detail_page.dart';
import 'package:powergym_mobile/features/membership_transactions/presentation/pages/payment_detail_page.dart';
import 'package:powergym_mobile/features/membership_transactions/presentation/pages/membership_transaction_create_page.dart';
import 'package:powergym_mobile/features/membership_transactions/presentation/pages/member_membership_history_page.dart';
import 'package:powergym_mobile/features/membership_transactions/presentation/pages/nfc_debugger_page.dart';
import 'package:powergym_mobile/features/rfid_management/presentation/pages/rfid_management_page.dart';
import 'package:powergym_mobile/features/member_checkin/presentation/pages/member_checkin_page.dart';
import 'package:powergym_mobile/features/member_checkin/presentation/pages/member_checkin_history_page.dart';
import 'package:powergym_mobile/features/member_status/presentation/pages/member_status_page.dart';
import 'package:powergym_mobile/features/visits/presentation/pages/visits_page.dart';
import 'package:powergym_mobile/features/visits/presentation/pages/detail_visit_page.dart';
import 'package:powergym_mobile/features/sales/presentation/pages/sales_page.dart';
import 'package:powergym_mobile/features/sales/presentation/pages/sale_create_page.dart';
import 'package:powergym_mobile/features/sales/presentation/pages/sale_detail_page.dart';
import 'package:powergym_mobile/features/user_management/presentation/pages/user_management_page.dart';
import 'package:powergym_mobile/features/user_management/presentation/pages/user_detail_page.dart';
import 'package:powergym_mobile/features/user_management/presentation/pages/user_form_page.dart';
import 'package:powergym_mobile/features/user_management/data/models/user_management_models.dart';
import 'package:powergym_mobile/features/recycle_bin/presentation/pages/recycle_bin_page.dart';
import 'package:powergym_mobile/features/purchasing/requests/presentation/pages/purchase_requests_page.dart';
import 'package:powergym_mobile/features/purchasing/requests/presentation/pages/purchase_request_detail_page.dart';
import 'package:powergym_mobile/features/purchasing/requests/presentation/pages/purchase_request_form_page.dart';
import 'package:powergym_mobile/features/purchasing/requests/presentation/pages/purchase_request_decision_page.dart';
import 'package:powergym_mobile/features/purchasing/requests/data/models/purchase_request_models.dart';
import 'package:powergym_mobile/features/purchasing/stock_purchases/presentation/pages/stock_purchases_page.dart';
import 'package:powergym_mobile/features/purchasing/stock_purchases/presentation/pages/stock_purchase_detail_page.dart';
import 'package:powergym_mobile/features/purchasing/stock_purchases/presentation/pages/stock_purchase_form_page.dart';
import 'package:powergym_mobile/features/purchasing/receipts/presentation/pages/purchase_receipts_page.dart';
import 'package:powergym_mobile/features/purchasing/receipts/presentation/pages/purchase_receipt_detail_page.dart';
import 'package:powergym_mobile/features/opening_stock/data/models/opening_stock_models.dart';
import 'package:powergym_mobile/features/opening_stock/presentation/pages/opening_stocks_page.dart';
import 'package:powergym_mobile/features/opening_stock/presentation/pages/opening_stock_detail_page.dart';
import 'package:powergym_mobile/features/opening_stock/presentation/pages/opening_stock_form_page.dart';
import 'package:powergym_mobile/features/reports/presentation/pages/reports_page.dart';
import 'package:powergym_mobile/features/reports/presentation/pages/purchasing_report_detail_page.dart';
import 'package:powergym_mobile/features/printer/presentation/pages/printer_settings_page.dart';
import 'package:powergym_mobile/widgets/mobile_scaffold.dart';
import 'package:powergym_mobile/core/navigation/mobile_navigation.dart';
import 'package:powergym_mobile/core/router/route_access.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRouterRefreshNotifier();
  ref.onDispose(refreshNotifier.dispose);
  ref.listen(authControllerProvider, (_, next) => refreshNotifier.refresh());

  return GoRouter(
    initialLocation: '/auth-loading',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      return authRedirect(auth: auth, location: state.matchedLocation);
    },
    routes: [
      GoRoute(
        path: '/auth-loading',
        builder: (context, state) => const AuthLoadingPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/mandatory-password-change',
        builder: (context, state) => const MandatoryPasswordChangePage(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            MobileScaffold(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/memberships',
            builder: (context, state) => const PackagesPage(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const PackageFormPage(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => PackageDetailPage(
                  id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) {
                      final id = int.tryParse(state.pathParameters['id'] ?? '');
                      final extra = state.extra;

                      if (extra is! MembershipPackageModel &&
                          (id == null || id <= 0)) {
                        return const Scaffold(
                          body: Center(
                            child: Text('ID paket tidak valid.'),
                          ),
                        );
                      }

                      return PackageFormPage(
                        package: extra is MembershipPackageModel
                            ? extra
                            : null,
                        packageId: extra is MembershipPackageModel ? null : id,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/products',
            builder: (context, state) => const ProductsPage(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const ProductFormPage(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => ProductDetailPage(
                  id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) {
                      final id = int.tryParse(state.pathParameters['id'] ?? '');
                      final extra = state.extra;

                      if (extra is! ProductModel && (id == null || id <= 0)) {
                        return const Scaffold(
                          body: Center(
                            child: Text('ID produk tidak valid.'),
                          ),
                        );
                      }

                      return ProductFormPage(
                        product: extra is ProductModel ? extra : null,
                        productId: extra is ProductModel ? null : id,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: '/members',
            builder: (context, state) => const MembersPage(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const MemberFormPage(),
              ),
              GoRoute(
                path: ':memberId',
                builder: (context, state) => MemberDetailPage(
                  memberId:
                      int.tryParse(state.pathParameters['memberId'] ?? '') ?? 0,
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) {
                      final memberId = int.tryParse(
                        state.pathParameters['memberId'] ?? '',
                      );

                      if (memberId == null || memberId <= 0) {
                        return const Scaffold(
                          body: SafeArea(
                            child: Center(
                              child: Text('ID member tidak valid.'),
                            ),
                          ),
                        );
                      }

                      final extra = state.extra;

                      return MemberFormPage(
                        member: extra is MemberModel ? extra : null,
                        memberId: extra is MemberModel ? null : memberId,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/categories',
            builder: (context, state) => const CategoriesPage(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const CategoryFormPage(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => CategoryDetailPage(
                  id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) {
                      final id = int.tryParse(state.pathParameters['id'] ?? '');
                      final extra = state.extra;

                      if (extra is! CategoryModel &&
                          (id == null || id <= 0)) {
                        return const Scaffold(
                          body: Center(
                            child: Text('ID kategori tidak valid.'),
                          ),
                        );
                      }

                      return CategoryFormPage(
                        category: extra is CategoryModel ? extra : null,
                        categoryId: extra is CategoryModel ? null : id,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/suppliers',
            builder: (context, state) => const SuppliersPage(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const SupplierFormPage(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => SupplierDetailPage(
                  id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) {
                      final id = int.tryParse(state.pathParameters['id'] ?? '');
                      final extra = state.extra;

                      if (extra is! SupplierModel &&
                          (id == null || id <= 0)) {
                        return const Scaffold(
                          body: Center(
                            child: Text('ID supplier tidak valid.'),
                          ),
                        );
                      }

                      return SupplierFormPage(
                        supplier: extra is SupplierModel ? extra : null,
                        supplierId: extra is SupplierModel ? null : id,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsPage(),
          ),
          GoRoute(
            path: '/printer-settings',
            builder: (context, state) => const PrinterSettingsPage(),
          ),
          GoRoute(
            path: '/users',
            builder: (context, state) => const UserManagementPage(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const UserFormPage(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => UserDetailPage(
                  id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) {
                      final id = int.tryParse(state.pathParameters['id'] ?? '');
                      final extra = state.extra;

                      if (extra is! UserModel && (id == null || id <= 0)) {
                        return const Scaffold(
                          body: Center(
                            child: Text('ID pengguna tidak valid.'),
                          ),
                        );
                      }

                      return UserFormPage(
                        user: extra is UserModel ? extra : null,
                        userId: extra is UserModel ? null : id,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/recycle-bin',
            builder: (context, state) => const RecycleBinPage(),
          ),
          GoRoute(
            path: '/purchase-requests',
            builder: (context, state) => const PurchaseRequestsPage(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const PurchaseRequestFormPage(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => PurchaseRequestDetailPage(
                  id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) {
                      final request = state.extra;

                      if (request is! PurchaseRequestModel) {
                        return const Scaffold(
                          body: Center(
                            child: Text('Data permintaan tidak tersedia.'),
                          ),
                        );
                      }

                      return PurchaseRequestFormPage(request: request);
                    },
                  ),
                  GoRoute(
                    path: 'decision',
                    builder: (context, state) {
                      final request = state.extra;

                      if (request is! PurchaseRequestModel) {
                        return const Scaffold(
                          body: Center(
                            child: Text('Data permintaan tidak tersedia.'),
                          ),
                        );
                      }

                      return PurchaseRequestDecisionPage(request: request);
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/stock-purchases',
            builder: (context, state) => const StockPurchasesPage(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const StockPurchaseFormPage(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => StockPurchaseDetailPage(
                  id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) => StockPurchaseFormPage(
                      purchaseId: int.tryParse(
                        state.pathParameters['id'] ?? '',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/purchase-receipts',
            builder: (context, state) => const PurchaseReceiptsPage(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final id = int.tryParse(state.pathParameters['id'] ?? '');

                  if (id == null || id <= 0) {
                    return const Scaffold(
                      body: Center(
                        child: Text('ID penerimaan tidak valid.'),
                      ),
                    );
                  }

                  return PurchaseReceiptDetailPage(id: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/opening-stock',
            builder: (context, state) => const OpeningStocksPage(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const OpeningStockFormPage(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => OpeningStockDetailPage(
                  id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) => OpeningStockFormPage(
                      item: state.extra is OpeningStockModel
                          ? state.extra as OpeningStockModel
                          : null,
                      itemId: int.tryParse(state.pathParameters['id'] ?? ''),
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/membership-transactions',
            builder: (context, state) =>
                const MembershipTransactionsPage(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => MembershipTransactionCreatePage(
                  memberId: int.tryParse(
                    state.uri.queryParameters['memberId'] ?? '',
                  ),
                ),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) =>
                    MembershipTransactionDetailPage(
                  id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                ),
              ),
              GoRoute(
                path: 'member/:memberId/history',
                builder: (context, state) {
                  final extra = state.extra;
                  final display = extra is ({String name, String code})
                      ? extra
                      : null;

                  return MemberMembershipHistoryPage(
                    memberId:
                        int.tryParse(state.pathParameters['memberId'] ?? '') ??
                        0,
                    memberName: display?.name,
                    memberCode: display?.code,
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: '/membership-payments',
            builder: (context, state) => const MembershipPaymentsPage(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => PaymentDetailPage(
                  id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/nfc-debugger',
            builder: (context, state) => const NfcDebuggerPage(),
          ),
          GoRoute(
            path: '/rfid-management',
            builder: (context, state) => const RfidManagementPage(),
          ),
          GoRoute(
            path: '/member-checkin',
            builder: (context, state) => const MemberCheckinPage(),
          ),
          GoRoute(
            path: '/member-checkin-history',
            builder: (context, state) => const MemberCheckinHistoryPage(),
          ),
          GoRoute(
            path: '/member-status',
            builder: (context, state) => const MemberStatusPage(),
          ),
          GoRoute(
            path: '/visits',
            builder: (context, state) => const VisitsPage(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => VisitDetailPage(
                  id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/sales',
            builder: (context, state) => const SalesPage(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const SaleCreatePage(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => SaleDetailPage(
                  id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const ReportsPage(),
            routes: [
              GoRoute(
                path: 'purchases/:id',
                builder: (context, state) =>
                    PurchasingReportDetailPage(
                  id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

String? authRedirect({
  required AuthState auth,
  required String location,
  Iterable<MobileRouteAccess> routes =
      MobileRouteRegistry.authenticatedRoutes,
}) {
  if (auth.status == AuthStatus.initializing) {
    return location == '/auth-loading' ? null : '/auth-loading';
  }

  if (auth.status == AuthStatus.error &&
      auth.errorContext == AuthErrorContext.session) {
    return location == '/auth-loading' ? null : '/auth-loading';
  }

  if (!auth.isAuthenticated) {
    return location == '/login' ? null : '/login';
  }

  if (auth.user?.mustChangePassword == true) {
    return location == '/mandatory-password-change'
        ? null
        : '/mandatory-password-change';
  }

  final access = identical(routes, MobileRouteRegistry.authenticatedRoutes)
      ? MobileRouteRegistry.find(location)
      : routes
          .where(
            (route) =>
                location == route.path ||
                location.startsWith('${route.path}/'),
          )
          .firstOrNull;

  if (access != null &&
      !access.allows(MobileNavigationRoleMapper.fromUser(auth.user!)) &&
      location != '/settings') {
    return '/settings';
  }

  if (location == '/login' || location == '/auth-loading') {
    return '/dashboard';
  }

  if (location == '/mandatory-password-change') {
    return '/settings';
  }

  return null;
}

class AuthLoadingPage extends ConsumerStatefulWidget {
  const AuthLoadingPage({super.key});

  @override
  ConsumerState<AuthLoadingPage> createState() => _AuthLoadingPageState();
}

class _AuthLoadingPageState extends ConsumerState<AuthLoadingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.75,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutBack,
      ),
    );

    _animationController.forward();

    Future<void>.microtask(
      () => ref.read(authControllerProvider.notifier).restoreSession(),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final error = auth.error;

    return Scaffold(
      backgroundColor: const Color(0xFF111318),
      body: SafeArea(
        child: Center(
          child: error == null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: ScaleTransition(
                        scale: _scaleAnimation,
                        child: Image.asset(
                          'assets/images/power_gym_logo.png',
                          width: 140,
                          height: 140,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'POWER GYM',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'CALISTHENIC MANAGEMENT SYSTEM',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 40),
                    const SizedBox(
                      width: 25,
                      height: 25,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFFFF8A00),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Memuat aplikasi...',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Sesi tidak dapat diverifikasi.',
                      style: TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => ref
                          .read(authControllerProvider.notifier)
                          .continueToLogin(),
                      child: const Text('Masuk kembali'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _AuthRouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}
