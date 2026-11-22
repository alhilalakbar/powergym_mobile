import 'package:flutter/material.dart';

import 'package:powergym_mobile/features/reports/data/models/report_models.dart';
import 'package:powergym_mobile/features/reports/presentation/formatters/report_value_formatter.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';

class RevenueComparisonView extends StatelessWidget {
  const RevenueComparisonView({required this.item, super.key});
  final ReportComparison item;
  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      children: [
        MobileDetailField(
          label: reportLabel('current'),
          value: formatReportValue('current', item.values['current']),
        ),
        MobileDetailField(
          label: reportLabel('previous'),
          value: formatReportValue('previous', item.values['previous']),
        ),
        MobileDetailField(
          label: reportLabel('difference'),
          value: formatReportValue('difference', item.values['difference']),
        ),
        MobileDetailField(
          label: reportLabel('percentage_change'),
          value: formatReportValue(
            'percentage_change',
            item.values['percentage_change'],
          ),
        ),
        MobileDetailField(
          label: reportLabel('direction'),
          value: formatReportValue('direction', item.values['direction']),
        ),
      ],
    ),
  );
}
