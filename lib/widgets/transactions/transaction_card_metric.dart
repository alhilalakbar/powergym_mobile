import 'package:flutter/material.dart';

import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';

class TransactionCardMetric extends StatelessWidget {
  const TransactionCardMetric({
    required this.label,
    required this.value,
    super.key,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return MobileMetricPair(
      label: label,
      value: value,
      valueColor: valueColor,
    );
  }
}
