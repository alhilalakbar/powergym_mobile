import 'package:flutter/material.dart';

import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/features/reports/data/models/report_models.dart';
import 'package:powergym_mobile/features/reports/presentation/formatters/report_value_formatter.dart';
import 'package:powergym_mobile/widgets/app_card.dart';

class ReportTransactionCard extends StatelessWidget {
  const ReportTransactionCard({
    required this.item,
    required this.onTap,
    super.key,
  });
  final ReportTransaction item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    child: ListTile(
      title: Text(item.code),
      subtitle: Text(
        '${reportStatusLabel(item.status)} • ${reportPaymentMethodLabel(item.method)}\n'
        '${formatMobileDateTime(item.paidAt)}',
      ),
      isThreeLine: true,
      trailing: Text(formatMobileCurrency(item.amount)),
      onTap: onTap,
    ),
  );
}
