/// Formats backend dates for the Mobile presentation layer.
///
/// Date-only values remain date-only. Timestamp values are interpreted as an
/// instant and displayed in the operational Asia/Jakarta timezone.
String formatMobileDate(String? value) {
  if (value == null || value.trim().isEmpty) return '-';
  final raw = value.trim();
  final dateOnly = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(raw);
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return '—';
  if (dateOnly) return _date(parsed.year, parsed.month, parsed.day);
  final jakarta = parsed.toUtc().add(const Duration(hours: 7));
  return '${_date(jakarta.year, jakarta.month, jakarta.day)} - '
      '${_two(jakarta.hour)}:${_two(jakarta.minute)} WIB';
}

String formatMobileTime(String? value) {
  if (value == null || value.trim().isEmpty) return '—';
  final parsed = DateTime.tryParse(value.trim());
  if (parsed == null) return '—';
  final jakarta = parsed.toUtc().add(const Duration(hours: 7));
  return '${_two(jakarta.hour)}:${_two(jakarta.minute)} WIB';
}

String formatMobileDateTime(String? value) {
  if (value == null || value.trim().isEmpty) return '—';
  final parsed = DateTime.tryParse(value.trim());
  if (parsed == null || RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value.trim())) {
    return '—';
  }
  final jakarta = parsed.toUtc().add(const Duration(hours: 7));
  return '${_date(jakarta.year, jakarta.month, jakarta.day)} - '
      '${_two(jakarta.hour)}:${_two(jakarta.minute)} WIB';
}

String formatMobileDateRange(String? start, String? end) {
  final formattedStart = formatMobileDate(start);
  final formattedEnd = formatMobileDate(end);
  if (formattedStart == '—' || formattedEnd == '—') return '—';
  if (formattedStart == formattedEnd) return formattedStart;
  return '$formattedStart - $formattedEnd';
}

String _date(int year, int month, int day) =>
    '${year.toString().padLeft(4, '0')}-${_two(month)}-${_two(day)}'
        .split('-')
        .reversed
        .join('-');

String _two(int value) => value.toString().padLeft(2, '0');
