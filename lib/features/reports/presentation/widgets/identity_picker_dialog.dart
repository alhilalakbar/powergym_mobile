import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/nfc/nfc_reader.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/features/members/data/models/member_models.dart';
import 'package:powergym_mobile/features/members/presentation/viewmodels/member_providers.dart';
import 'package:powergym_mobile/features/rfid_management/data/models/rfid_management_models.dart';
import 'package:powergym_mobile/features/rfid_management/presentation/viewmodels/rfid_management_providers.dart';
import 'package:powergym_mobile/features/user_management/data/models/user_management_models.dart';
import 'package:powergym_mobile/features/user_management/presentation/viewmodels/user_management_providers.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/status_badge.dart';

enum IdentityPickerKind { member, operator, rfid }

class IdentitySelection {
  const IdentitySelection({
    required this.id,
    required this.label,
    this.clear = false,
  });
  final int id;
  final String label;
  final bool clear;
}

Future<IdentitySelection?> showIdentityPickerDialog(
  BuildContext context, {
  required IdentityPickerKind kind,
  IdentitySelection? selected,
}) => showModalBottomSheet<IdentitySelection?>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _IdentityPickerSheet(kind: kind, selected: selected),
);

class _IdentityPickerSheet extends ConsumerStatefulWidget {
  const _IdentityPickerSheet({required this.kind, this.selected});
  final IdentityPickerKind kind;
  final IdentitySelection? selected;
  @override
  ConsumerState<_IdentityPickerSheet> createState() =>
      _IdentityPickerSheetState();
}

class _IdentityPickerSheetState extends ConsumerState<_IdentityPickerSheet> {
  final searchController = TextEditingController();
  Timer? debounce;
  int page = 1;
  String search = '';
  String status = 'all';
  bool scanning = false;

  @override
  void dispose() {
    debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  String get title => switch (widget.kind) {
    IdentityPickerKind.member => 'Pilih Member',
    IdentityPickerKind.operator => 'Pilih Operator',
    IdentityPickerKind.rfid => 'Pilih Kartu RFID',
  };

  @override
  Widget build(BuildContext context) {
    final state = switch (widget.kind) {
      IdentityPickerKind.member => ref.watch(
        memberListProvider(
          MemberListQuery(page: page, search: search, status: status),
        ),
      ),
      IdentityPickerKind.operator => ref.watch(
        userListProvider(UserListQuery(page: page, search: search)),
      ),
      IdentityPickerKind.rfid => ref.watch(
        globalRfidCardsProvider(
          GlobalRfidCardsQuery(page: page, search: search, status: status),
        ),
      ),
    };
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .8,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: searchController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: widget.kind == IdentityPickerKind.rfid
                      ? 'Cari UID kartu RFID'
                      : 'Cari nama atau kode',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: search.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            searchController.clear();
                            _searchChanged('');
                          },
                          icon: const Icon(Icons.clear),
                        ),
                ),
                onChanged: _searchChanged,
              ),
              if (widget.kind != IdentityPickerKind.operator) ...[
                const SizedBox(height: AppSpacing.sm),
                _statusFilter(),
              ],
              if (widget.kind == IdentityPickerKind.rfid) ...[
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: scanning ? null : _scan,
                  icon: scanning
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.nfc_outlined),
                  label: Text(scanning ? 'Menunggu kartu...' : 'Scan RFID'),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Expanded(child: _results(state)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: widget.selected == null
                        ? null
                        : () => Navigator.pop(
                            context,
                            const IdentitySelection(
                              id: 0,
                              label: '',
                              clear: true,
                            ),
                          ),
                    child: const Text('Hapus pilihan'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Tutup'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusFilter() => DropdownButtonFormField<String>(
    initialValue: status,
    decoration: const InputDecoration(labelText: 'Status'),
    items: const [
      DropdownMenuItem(value: 'all', child: Text('Semua')),
      DropdownMenuItem(value: 'aktif', child: Text('Aktif')),
      DropdownMenuItem(value: 'nonaktif', child: Text('Nonaktif')),
    ],
    onChanged: (value) => setState(() {
      status = value ?? 'all';
      page = 1;
    }),
  );

  void _searchChanged(String value) {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        search = value.trim();
        page = 1;
      });
    });
  }

  Widget _results(AsyncValue<Object> state) => state.when(
    loading: () => const LoadingState(),
    error: (error, _) => ErrorState(
      message: error is AppException
          ? error.userMessage
          : 'Data tidak dapat dimuat.',
      onRetry: () => setState(() {}),
    ),
    data: (value) {
      final result = value as dynamic;
      final items = result.items as List<dynamic>;
      if (items.isEmpty) {
        return const EmptyState(message: 'Data tidak ditemukan.');
      }
      return Column(
        children: [
          Expanded(
            child: ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
              itemBuilder: (context, index) => _item(items[index]),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: result.meta.currentPage > 1
                    ? () => setState(() => page--)
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Text('${result.meta.currentPage} / ${result.meta.lastPage}'),
              IconButton(
                onPressed: result.meta.currentPage < result.meta.lastPage
                    ? () => setState(() => page++)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      );
    },
  );

  Widget _item(dynamic item) {
    final selection = switch (widget.kind) {
      IdentityPickerKind.member => IdentitySelection(
        id: (item as MemberModel).id,
        label: '${item.name} — ${item.code}',
      ),
      IdentityPickerKind.operator => IdentitySelection(
        id: (item as UserModel).id,
        label: '${item.fullName} — ${item.username}',
      ),
      IdentityPickerKind.rfid => IdentitySelection(
        id: (item as RfidCardModel).id,
        label: item.uid,
      ),
    };
    return Card(
      child: ListTile(
        title: Text(selection.label),
        subtitle: switch (widget.kind) {
          IdentityPickerKind.member => Text((item as MemberModel).status),
          IdentityPickerKind.operator => Text((item as UserModel).role.name),
          IdentityPickerKind.rfid => Row(
            children: [
              Text((item as RfidCardModel).status),
              const SizedBox(width: AppSpacing.sm),
              if (item.member != null)
                Text('${item.member!['nama_member'] ?? ''}'),
            ],
          ),
        },
        trailing: widget.kind == IdentityPickerKind.rfid
            ? StatusBadge(label: (item as RfidCardModel).status)
            : null,
        onTap: () => Navigator.pop(context, selection),
      ),
    );
  }

  Future<void> _scan() async {
    setState(() => scanning = true);
    try {
      final reader = NfcReader();
      if (!await reader.isAvailable()) {
        throw StateError('NFC tidak tersedia atau belum diaktifkan.');
      }
      final scan = await reader.scan();
      if (!mounted) return;
      final resolution = await ref
          .read(rfidManagementRepositoryProvider)
          .resolve(scan.normalizedUid);
      if (mounted) {
        Navigator.pop(
          context,
          IdentitySelection(id: resolution.cardId, label: resolution.uid),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_message(error))));
      }
    } finally {
      if (mounted) setState(() => scanning = false);
    }
  }
}

String _message(Object error) =>
    error is AppException ? error.userMessage : 'Data tidak dapat diproses.';
