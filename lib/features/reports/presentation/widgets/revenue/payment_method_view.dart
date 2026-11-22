import 'package:flutter/material.dart';

import 'package:powergym_mobile/features/reports/presentation/formatters/report_value_formatter.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';

class PaymentMethodView extends StatelessWidget {
  const PaymentMethodView({required this.values, super.key});
  final Map<String, List<Map<String, dynamic>>> values;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final group in values.entries)
        for (final item in group.value)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MobileDetailField(
                  label: 'Kategori',
                  value: reportModuleLabel(group.key),
                ),
                for (final entry in item.entries)
                  MobileDetailField(
                    label: reportLabel(entry.key),
                    value: formatReportValue(entry.key, entry.value),
                  ),
              ],
            ),
          ),
    ],
  );
}
