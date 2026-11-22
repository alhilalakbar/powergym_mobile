import 'package:flutter/material.dart';

import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/features/reports/presentation/formatters/report_value_formatter.dart';
import 'package:powergym_mobile/widgets/app_card.dart';

class ReportSummaryGrid extends StatelessWidget {
  const ReportSummaryGrid({required this.values, super.key});
  final Map<String, dynamic> values;

  @override
  Widget build(BuildContext context) {
    final cards = [
      for (final entry in values.entries)
        if (entry.value is num || entry.value is String)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reportLabel(entry.key)),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  formatReportValue(entry.key, entry.value),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = AppSpacing.sm;
        final twoColumns = constraints.maxWidth >= 280;
        final width = twoColumns
            ? (constraints.maxWidth - spacing) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final card in cards)
              SizedBox(
                width: width,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 112),
                  child: card,
                ),
              ),
          ],
        );
      },
    );
  }
}
