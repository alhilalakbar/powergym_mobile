import 'package:flutter/material.dart';

class ReportPeriodFilter extends StatefulWidget {
  const ReportPeriodFilter({required this.onChanged, super.key});
  final void Function(String?, String?) onChanged;
  @override
  State<ReportPeriodFilter> createState() => _ReportPeriodFilterState();
}

class _ReportPeriodFilterState extends State<ReportPeriodFilter> {
  String? value;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    initialValue: value,
    decoration: const InputDecoration(labelText: 'Periode'),
    items: const [
      DropdownMenuItem(value: 'today', child: Text('Hari ini')),
      DropdownMenuItem(value: 'last7', child: Text('7 hari terakhir')),
      DropdownMenuItem(value: 'month', child: Text('Bulan ini')),
      DropdownMenuItem(value: 'last_month', child: Text('Bulan lalu')),
      DropdownMenuItem(value: 'year', child: Text('Tahun ini')),
      DropdownMenuItem(value: 'custom', child: Text('Pilih rentang')),
    ],
    onChanged: (selected) async {
      if (selected == null) return;
      final now = DateTime.now();
      DateTime start = DateTime(now.year, now.month, now.day);
      DateTime end = start;
      if (selected == 'last7') start = end.subtract(const Duration(days: 6));
      if (selected == 'month') start = DateTime(end.year, end.month);
      if (selected == 'last_month') {
        start = DateTime(end.year, end.month - 1, 1);
        end = DateTime(end.year, end.month, 0);
      }
      if (selected == 'year') start = DateTime(end.year, 1, 1);
      if (selected == 'custom') {
        final range = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
        );
        if (range == null) return;
        start = range.start;
        end = range.end;
      }
      if (!mounted) return;
      setState(() => value = selected);
      widget.onChanged(_date(start), _date(end));
    },
  );

  String _date(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
