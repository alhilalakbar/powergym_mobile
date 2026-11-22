import 'package:flutter/material.dart';

class ReportSearchFilter extends StatelessWidget {
  const ReportSearchFilter({required this.onChanged, super.key});
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => TextField(
    onChanged: onChanged,
    decoration: const InputDecoration(
      labelText: 'Cari',
      prefixIcon: Icon(Icons.search),
    ),
  );
}
