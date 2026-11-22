import 'package:flutter/material.dart';

import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/features/reports/data/models/report_models.dart';
import 'package:powergym_mobile/widgets/app_card.dart';

class ReportSummaryCards extends StatelessWidget {
  const ReportSummaryCards({required this.summary, super.key});
  final ReportSummary summary;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [
      for (final entry in {
        'Total': summary.number('total_revenue'),
        'Produk': summary.number('product_revenue'),
        'Keanggotaan': summary.number('membership_revenue'),
        'Kunjungan': summary.number('visit_revenue'),
        'HPP': summary.number('total_hpp'),
        'Laba': summary.number('product_profit'),
      }.entries)
        SizedBox(
          width: 160,
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.key),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  formatMobileCurrency(entry.value),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
    ],
  );
}
