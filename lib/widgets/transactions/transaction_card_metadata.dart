import 'package:flutter/material.dart';

import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';

class TransactionCardMetadata extends StatelessWidget {
  const TransactionCardMetadata({
    required this.label,
    required this.value,
    super.key,
    this.icon,
  });

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return MobileMetaRow(
      label: label,
      value: value,
      icon: icon,
    );
  }
}
