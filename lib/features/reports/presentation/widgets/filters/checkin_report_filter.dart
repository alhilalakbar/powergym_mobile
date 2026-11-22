import 'package:flutter/material.dart';

import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/features/reports/presentation/widgets/identity_picker_dialog.dart';

class CheckinReportFilter extends StatelessWidget {
  const CheckinReportFilter({
    required this.member,
    required this.operator,
    required this.rfid,
    required this.onMember,
    required this.onOperator,
    required this.onRfid,
    required this.onClearMember,
    required this.onClearOperator,
    required this.onClearRfid,
    super.key,
  });
  final IdentitySelection? member, operator, rfid;
  final VoidCallback onMember, onOperator, onRfid;
  final VoidCallback onClearMember, onClearOperator, onClearRfid;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [
      _trigger('Nama Member', member, onMember, onClearMember),
      _trigger('Nama Operator', operator, onOperator, onClearOperator),
      _trigger('UID Kartu RFID', rfid, onRfid, onClearRfid),
    ],
  );

  Widget _trigger(
    String label,
    IdentitySelection? selection,
    VoidCallback onPressed,
    VoidCallback onClear,
  ) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.person_search_outlined),
        label: Text(selection?.label ?? 'Pilih $label'),
      ),
      if (selection != null)
        IconButton(
          tooltip: 'Hapus $label',
          onPressed: onClear,
          icon: const Icon(Icons.clear),
        ),
    ],
  );
}
