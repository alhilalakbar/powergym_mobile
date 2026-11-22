String formatMobileCurrency(Object? value) {
  if (value == null) return '—';
  final raw = value.toString().trim().replaceAll(',', '.');
  final match = RegExp(r'^(-?)(\d+)(?:\.(\d+))?$').firstMatch(raw);
  if (match == null) return '—';
  final negative = match.group(1) == '-';
  var integerPart = match.group(2)!;
  final fractionPart = match.group(3);
  if (fractionPart != null && fractionPart.length > 2) return '—';
  integerPart = integerPart.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  final integer = integerPart.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  final decimals = fractionPart == null || fractionPart.replaceAll('0', '').isEmpty
      ? ''
      : fractionPart.padRight(2, '0');
  final formatted = decimals.isEmpty ? integer : '$integer,$decimals';
  final isZero = integerPart == '0' && decimals.isEmpty;
  return '${negative && !isZero ? '-' : ''}Rp$formatted';
}

String formatMobileNumber(Object? value) {
  if (value == null) return '—';
  final input = '$value'.trim().replaceAll(',', '.');
  final match = RegExp(r'^(-?)(\d+)(?:\.(\d+))?$').firstMatch(input);
  if (match == null) return '—';
  final sign = match.group(1) ?? '';
  var integerPart = match.group(2)!;
  final fraction = match.group(3)?.replaceFirst(RegExp(r'0+$'), '');
  integerPart = integerPart.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  final grouped = integerPart.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '$sign$grouped${fraction == null || fraction.isEmpty ? '' : ',$fraction'}';
}

String formatMobilePercentage(Object? value) {
  final formatted = formatMobileNumber(value);
  return formatted == '—' ? formatted : '$formatted%';
}

String formatMobileQuantity(Object? value) {
  if (value == null) return '—';
  final raw = value.toString().trim().replaceAll(',', '.');
  final parsed = double.tryParse(raw);
  if (parsed == null) return '—';
  final formatted = parsed
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
  return formatMobileNumber(formatted);
}
