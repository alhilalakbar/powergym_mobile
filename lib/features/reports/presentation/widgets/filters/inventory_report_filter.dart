import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/features/categories/presentation/viewmodels/category_providers.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/filters/report_search_filter.dart';

class InventoryReportFilter extends ConsumerWidget {
  const InventoryReportFilter({
    required this.categoryId,
    required this.onChanged,
    required this.onCategoryChanged,
    super.key,
  });
  final int? categoryId;
  final ValueChanged<String> onChanged;
  final ValueChanged<int?> onCategoryChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(activeCategoryProvider);
    return Column(
      children: [
        ReportSearchFilter(onChanged: onChanged),
        const SizedBox(height: AppSpacing.sm),
        categories.when(
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => const SizedBox.shrink(),
          data: (result) => DropdownButtonFormField<int?>(
            initialValue: categoryId,
            decoration: const InputDecoration(labelText: 'Kategori'),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('Semua kategori'),
              ),
              ...result.items.map(
                (item) => DropdownMenuItem<int?>(
                  value: item.id,
                  child: Text(item.name),
                ),
              ),
            ],
            onChanged: onCategoryChanged,
          ),
        ),
      ],
    );
  }
}
