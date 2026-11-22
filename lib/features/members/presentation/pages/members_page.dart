import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/shared/models/pagination.dart';
import 'package:powergym_mobile/features/members/data/models/member_models.dart';
import 'package:powergym_mobile/features/members/presentation/viewmodels/member_providers.dart';
import 'package:powergym_mobile/features/members/presentation/widgets/member_card.dart';

class MembersPage extends ConsumerStatefulWidget {
  const MembersPage({super.key});

  @override
  ConsumerState<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends ConsumerState<MembersPage> {
  final _search = TextEditingController();
  Timer? _debounce;
  int _page = 1;
  String _searchValue = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  MemberListQuery get _query =>
      MemberListQuery(page: _page, search: _searchValue, status: 'aktif');

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(memberListProvider(_query));

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(memberListProvider(_query)),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _search,
            decoration: const InputDecoration(
              labelText: 'Cari kode atau nama member',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: _onSearch,
          ),
          const SizedBox(height: AppSpacing.md),
          async.when(
            loading: () => const LoadingState(),
            error: (error, _) => ErrorState(
              message: error is AppException
                  ? error.userMessage
                  : 'Member tidak dapat dimuat.',
              onRetry: () => ref.invalidate(memberListProvider(_query)),
            ),
            data: (result) => _list(result),
          ),
        ],
      ),
    );
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        setState(() {
          _searchValue = value.trim();
          _page = 1;
        });
      }
    });
  }

  Widget _list(PageResult<MemberModel> result) {
    if (result.items.isEmpty) {
      return EmptyState(
        message: _searchValue.isEmpty
            ? 'Belum ada member.'
            : 'Member tidak ditemukan.',
      );
    }

    return Column(
      children: [
        ...result.items.map(
          (member) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: MemberCard(
              member: member,
              onTap: () => context.push('/members/${member.id}'),
            ),
          ),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 8,
          children: [
            Text(
              'Halaman ${result.meta.currentPage} dari ${result.meta.lastPage}',
            ),
            Row(
              children: [
                IconButton(
                  onPressed: result.meta.currentPage > 1
                      ? () => setState(() => _page--)
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  onPressed: result.meta.currentPage < result.meta.lastPage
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
}

