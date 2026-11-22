import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/navigation/mobile_navigation.dart';
import 'package:powergym_mobile/core/theme/app_colors.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';
import 'package:powergym_mobile/features/authentication/domain/auth_user.dart';
import 'package:powergym_mobile/widgets/auto_sizing_title.dart';

class MobileScaffold extends ConsumerWidget {
  const MobileScaffold({
    required this.child,
    required this.location,
    super.key,
  });
  final Widget child;
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final items = user == null
        ? const <MobileNavigationItem>[]
        : MobileNavigationRegistry.forUser(user);
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 48,
        titleSpacing: 0,
        leading: Builder(
          builder: (context) => IconButton(
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            padding: EdgeInsets.zero,
            tooltip: 'Buka menu navigasi',
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: const Icon(Icons.menu),
          ),
        ),
        title: AutoSizingTitle(text: _titleFor(location, items)),
        actions: [
          if (location != '/dashboard' && location != '/settings')
            IconButton(
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              padding: EdgeInsets.zero,
              tooltip: 'Kembali',
              onPressed: () => _goBack(context),
              icon: const Icon(Icons.arrow_back),
            ),
          if (location == '/settings')
            IconButton(
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              padding: EdgeInsets.zero,
              tooltip: 'Kembali ke Dashboard',
              onPressed: () => context.go('/dashboard'),
              icon: const Icon(Icons.arrow_back),
            ),
          if (user != null)
            IconButton(
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              padding: EdgeInsets.zero,
              tooltip: 'Pengaturan Profil',
              onPressed: () => context.go('/settings'),
              icon: const Icon(Icons.account_circle_outlined),
            ),
        ],
      ),
      drawer: _NavigationDrawer(
        items: items,
        location: location,
        userName: user?.namaLengkap ?? '',
        roleName: user?.roleName ?? '',
      ),
      floatingActionButton: _fabFor(context, user, location),
      body: SafeArea(child: child),
    );
  }

  String _titleFor(String location, List<MobileNavigationItem> items) {
    const detailTitles = <String, String>{
      '/settings': 'Pengaturan Profil',
      '/memberships/new': 'Tambah Paket Membership',
      '/products/new': 'Tambah Produk',
      '/members/new': 'Tambah Member',
      '/categories/new': 'Tambah Kategori',
      '/suppliers/new': 'Tambah Supplier',
      '/users/new': 'Tambah Pengguna',
      '/purchase-requests/new': 'Buat Permintaan',
      '/stock-purchases/new': 'Pembelian Stok Baru',
      '/purchase-receipts/': 'Detail Penerimaan',
      '/opening-stock/new': 'Stok Awal Baru',
      '/opening-stock/': 'Detail Stok Awal',
      '/membership-transactions/new': 'Buat Transaksi Membership',
      '/membership-transactions/member/': 'Riwayat Membership',
      '/membership-transactions/': 'Detail Membership',
      '/membership-payments/': 'Detail Pembayaran',
      '/visits/': 'Detail Kunjungan',
      '/sales/new': 'Transaksi Penjualan Baru',
      '/sales/': 'Detail Penjualan',
      '/reports/purchases/': 'Detail Pembelian',
    };
    if (location.contains('/edit')) {
      if (location.startsWith('/memberships/')) return 'Edit Paket Membership';
      if (location.startsWith('/products/')) return 'Edit Produk';
      if (location.startsWith('/members/')) return 'Edit Member';
      if (location.startsWith('/categories/')) return 'Edit Kategori';
      if (location.startsWith('/suppliers/')) return 'Edit Supplier';
      if (location.startsWith('/users/')) return 'Edit Pengguna';
      if (location.startsWith('/purchase-requests/')) return 'Edit Permintaan';
      if (location.startsWith('/stock-purchases/'))
        return 'Edit Pembelian Stok';
      if (location.startsWith('/opening-stock/')) return 'Edit Draft Stok Awal';
    }
    for (final entry in detailTitles.entries) {
      if (location == entry.key) return entry.value;
    }
    const genericTitles = <String, String>{
      '/memberships/': 'Detail Paket Membership',
      '/membership-transactions/member/': 'Riwayat Membership',
      '/products/': 'Detail Produk',
      '/members/': 'Detail Member',
      '/categories/': 'Detail Kategori',
      '/suppliers/': 'Detail Supplier',
      '/users/': 'Detail Pengguna',
      '/purchase-requests/': 'Detail Permintaan',
      '/stock-purchases/': 'Detail Pembelian Stok',
    };
    for (final entry in genericTitles.entries) {
      if (location.startsWith(entry.key)) return entry.value;
    }
    return items
            .where(
              (item) =>
                  location == item.routePath ||
                  location.startsWith('${item.routePath}/'),
            )
            .map((item) => item.label)
            .firstOrNull ??
        'Power Gym';
  }

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/dashboard');
    }
  }

  Widget? _fabFor(BuildContext context, AuthUser? user, String location) {
    if (user == null) return null;
    final role = MobileNavigationRoleMapper.fromUser(user);
    final canManage =
        role == MobileNavigationRole.owner ||
        role == MobileNavigationRole.admin;
    final canAdmin = role == MobileNavigationRole.admin;
    final canCashier = role == MobileNavigationRole.kasir;
    final actions = <String, ({String label, IconData icon, String route})>{
      '/members': (
        label: 'Tambah Member',
        icon: Icons.person_add_alt_1,
        route: '/members/new',
      ),
      '/categories': (
        label: 'Tambah Kategori',
        icon: Icons.add,
        route: '/categories/new',
      ),
      '/products': (
        label: 'Tambah Produk',
        icon: Icons.add,
        route: '/products/new',
      ),
      '/memberships': (
        label: 'Tambah Paket',
        icon: Icons.add,
        route: '/memberships/new',
      ),
      '/suppliers': (
        label: 'Tambah Supplier',
        icon: Icons.add,
        route: '/suppliers/new',
      ),
      '/users': (
        label: 'Tambah Pengguna',
        icon: Icons.person_add_alt_1,
        route: '/users/new',
      ),
      '/purchase-requests': (
        label: 'Buat Permintaan',
        icon: Icons.add,
        route: '/purchase-requests/new',
      ),
      '/sales': (
        label: 'Transaksi Baru',
        icon: Icons.add_shopping_cart,
        route: '/sales/new',
      ),
      '/membership-transactions': (
        label: 'Buat Transaksi',
        icon: Icons.add_card,
        route: '/membership-transactions/new',
      ),
      '/opening-stock': (
        label: 'Tambah Stok Awal',
        icon: Icons.add,
        route: '/opening-stock/new',
      ),
      '/stock-purchases': (
        label: 'Buat Pembelian',
        icon: Icons.add_shopping_cart,
        route: '/stock-purchases/new',
      ),
    };
    final isListPage = !location.contains('/', 1);

    if (!isListPage) return null;

    final action = actions[location];
    if (action == null) return null;
    final managementRoute = const {
      '/categories',
      '/products',
      '/memberships',
      '/suppliers',
      '/users',
    }.contains(location);
    final adminOnlyRoute = const {
      '/purchase-requests',
      '/stock-purchases',
      '/opening-stock',
    }.contains(location);
    if (adminOnlyRoute && !canAdmin) {
      return null;
    }
    if (managementRoute && !canManage) return null;
    if (location == '/members') {
      // Member creation is available to all roles that can access the list.
    } else if (!managementRoute && !adminOnlyRoute && !canCashier) {
      return null;
    }
    return FloatingActionButton.extended(
      heroTag: 'mobile-create-$location',
      tooltip: action.label,
      onPressed: () => context.push(action.route),
      icon: Icon(action.icon),
      label: Text(action.label),
    );
  }
}

class _NavigationDrawer extends StatelessWidget {
  const _NavigationDrawer({
    required this.items,
    required this.location,
    required this.userName,
    required this.roleName,
  });
  final List<MobileNavigationItem> items;
  final String location;
  final String userName;
  final String roleName;

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<MobileNavigationItem>>{};
    for (final item in items) {
      groups.putIfAbsent(item.group, () => []).add(item);
    }
    return Drawer(
      backgroundColor: AppColors.sidebar,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/power_gym_logo.png',
                    width: 48,
                    height: 48,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'POWER GYM',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(userName, overflow: TextOverflow.ellipsis),
                        Text(
                          roleName,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            for (final entry in groups.entries) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.xs,
                ),
                child: Text(
                  entry.key.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: AppColors.primary, letterSpacing: 1.1),
                ),
              ),
              for (final item in entry.value)
                ListTile(
                  leading: Icon(item.icon),
                  title: Text(item.label),
                  selected:
                      location == item.routePath ||
                      location.startsWith('${item.routePath}/'),
                  selectedTileColor: AppColors.surface,
                  selectedColor: AppColors.primary,
                  onTap: () {
                    Navigator.of(context).pop();
                    context.go(item.routePath);
                  },
                ),
            ],
          ],
        ),
      ),
    );
  }
}
