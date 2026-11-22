import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/confirmation_dialog.dart';
import 'package:powergym_mobile/widgets/status_badge.dart';
import 'package:powergym_mobile/features/recycle_bin/data/models/recycle_bin_models.dart';
import 'package:powergym_mobile/features/recycle_bin/presentation/viewmodels/recycle_bin_providers.dart';

class RecycleBinPage extends ConsumerStatefulWidget {
  const RecycleBinPage({super.key});
  @override
  ConsumerState<RecycleBinPage> createState() => _RecycleBinPageState();
}

class _RecycleBinPageState extends ConsumerState<RecycleBinPage> {
  final _search = TextEditingController();
  Timer? _debounce;
  int _page = 1;
  String _searchValue = '', _type = 'all';
  RecycleBinQuery get _query =>
      RecycleBinQuery(page: _page, search: _searchValue, type: _type);

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(recycleBinListProvider(_query));
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(recycleBinListProvider(_query)),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          TextField(
            controller: _search,
            decoration: const InputDecoration(
              labelText: 'Cari nama atau kode',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) {
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 350), () {
                if (mounted) {
                  setState(() {
                    _searchValue = value.trim();
                    _page = 1;
                  });
                }
              });
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final entry in const {
                  'all': 'Semua',
                  'kategori': 'Kategori',
                  'produk': 'Produk',
                  'supplier': 'Supplier',
                  'paket': 'Paket',
                  'member': 'Member',
                }.entries)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(entry.value),
                      selected: _type == entry.key,
                      onSelected: (_) => setState(() {
                        _type = entry.key;
                        _page = 1;
                      }),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          async.when(
            loading: () => const LoadingState(),
            error: (error, _) => ErrorState(
              message: error is AppException
                  ? error.userMessage
                  : 'Recycle Bin tidak dapat dimuat.',
              onRetry: () => ref.invalidate(recycleBinListProvider(_query)),
            ),
            data: _list,
          ),
        ],
      ),
    );
  }

  Widget _list(PageResult<RecycleBinItemModel> result) {
    if (result.items.isEmpty) {
      return EmptyState(
        message: _searchValue.isEmpty
            ? 'Recycle Bin kosong.'
            : 'Data tidak ditemukan.',
      );
    }
    return Column(
      children: [
        for (final item in result.items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.restore_from_trash_outlined),
                title: Text(item.name),
                subtitle: Text(
                  '${_label(item.type)}${item.code == null ? '' : ' • ${item.code}'}',
                ),
                isThreeLine: true,
                trailing: Wrap(
                  children: [
                    StatusBadge(label: item.status),
                    IconButton(
                      tooltip: 'Pulihkan',
                      onPressed: () => _restore(item),
                      icon: const Icon(Icons.restore),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text(
              'Halaman ${result.meta.currentPage} dari ${result.meta.lastPage}',
            ),
            Row(
              children: [
                IconButton(
                  onPressed: _page > 1 ? () => setState(() => _page--) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  onPressed: _page < result.meta.lastPage
                      ? () => setState(() => _page++)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  String _label(String type) =>
      const {
        'kategori': 'Kategori',
        'produk': 'Produk',
        'supplier': 'Supplier',
        'paket': 'Paket membership',
        'member': 'Member',
      }[type] ??
      type;

  Future<void> _restore(RecycleBinItemModel item) async {
    if (!await showConfirmationDialog(
          context,
          title: 'Pulihkan data?',
          message: '${item.name} akan dikembalikan menjadi aktif.',
          confirmLabel: 'Pulihkan',
        ) ||
        !mounted) {
      return;
    }
    try {
      await ref.read(recycleBinRepositoryProvider).restore(item.type, item.id);
      if (mounted) {
        ref.invalidate(recycleBinListProvider(_query));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data berhasil dipulihkan.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is AppException
                  ? error.userMessage
                  : 'Data gagal dipulihkan.',
            ),
          ),
        );
      }
    }
  }
}
