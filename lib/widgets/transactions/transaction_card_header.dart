
import 'package:flutter/material.dart';

import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';

class TransactionCardHeader extends StatelessWidget {
  const TransactionCardHeader({
    required this.title,
    super.key,
    this.status,
    this.statusColor,
    this.showChevron = true,
    this.leading,
  });

  final String title;
  final String? status;
  final Color? statusColor;
  final bool showChevron;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return MobileCardHeader(
      title: title,
      status: status,
      statusColor: statusColor,
      leading: leading,
      action: showChevron
          ? const Icon(
              Icons.chevron_right,
              color: Colors.grey,
            )
          : null,
    );
  }
}
