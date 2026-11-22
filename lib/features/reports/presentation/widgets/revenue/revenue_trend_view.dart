import 'package:flutter/material.dart';

import 'package:powergym_mobile/features/reports/data/models/report_models.dart';
import 'package:powergym_mobile/features/reports/presentation/formatters/report_value_formatter.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';

class RevenueTrendView extends StatelessWidget {
  const RevenueTrendView({required this.items, super.key});
  final List<ReportTrend> items;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final item in items)
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(reportLabel('period')),
              Text(item.period),
              MobileDetailField(
                label: reportLabel('product_revenue'),
                value: formatReportValue(
                  'product_revenue',
                  item.values['product_revenue'],
                ),
              ),
              MobileDetailField(
                label: reportLabel('membership_revenue'),
                value: formatReportValue(
                  'membership_revenue',
                  item.values['membership_revenue'],
                ),
              ),
              MobileDetailField(
                label: reportLabel('visit_revenue'),
                value: formatReportValue(
                  'visit_revenue',
                  item.values['visit_revenue'],
                ),
              ),
              MobileDetailField(
                label: reportLabel('total_revenue'),
                value: formatReportValue(
                  'total_revenue',
                  item.values['total_revenue'],
                ),
              ),
            ],
          ),
        ),
    ],
  );
}
