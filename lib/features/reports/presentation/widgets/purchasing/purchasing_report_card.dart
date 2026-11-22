import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/features/reports/data/models/report_models.dart';
import 'package:powergym_mobile/features/reports/presentation/formatters/report_value_formatter.dart';
import 'package:powergym_mobile/widgets/app_card.dart';

class PurchasingReportCard extends StatelessWidget {
  const PurchasingReportCard({required this.item, super.key});
  final PurchasingReport item;
  @override
  Widget build(BuildContext context) => AppCard(
    child: ListTile(
      title: Text(item.code),
      subtitle: Text(
        '${formatMobileDate(item.date)}\n${item.supplier} • ${reportStatusLabel(item.receiptStatus)}',
      ),
      isThreeLine: true,
      trailing: Text(formatMobileCurrency(item.total)),
      onTap: () => context.push('/reports/purchases/${item.id}'),
    ),
  );
}
