import 'package:flutter/material.dart';

import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';

class MasterDataDetailCard extends StatelessWidget {
  const MasterDataDetailCard({
    required this.title,
    required this.details,
    super.key,
  });

  final String title;
  final List<MasterDataDetailItem> details;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.md),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < details.length; i++) ...[
          _buildDetailItem(context, details[i]),
          if (i < details.length - 1) const SizedBox(height: AppSpacing.sm),
        ],
      ],
    ),
  );

  Widget _buildDetailItem(BuildContext context, MasterDataDetailItem item) {
    final theme = Theme.of(context);

    final label = Text(
      item.label,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w500,
      ),
    );

    final value = Text(
      item.value,
      style: theme.textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w500,
        height: 1.4,
      ),
    );

    if (item.label == 'Alamat') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          label,
          const SizedBox(height: AppSpacing.xs),
          value,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: label),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Align(alignment: Alignment.centerRight, child: value),
        ),
      ],
    );
  }
}

class MasterDataDetailItem {
  const MasterDataDetailItem({required this.label, required this.value});

  final String label;
  final String value;
}
