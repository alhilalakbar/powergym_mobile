String normalizeRfidUid(String rawUid) {
  final value = rawUid.trim();
  if (RegExp(r'^\d+$').hasMatch(value)) return value;
  final parts = value.contains(':')
      ? value.split(':')
      : RegExp(r'^[0-9a-fA-F]+$').hasMatch(value) && value.length.isEven
      ? [
          for (var index = 0; index < value.length; index += 2)
            value.substring(index, index + 2),
        ]
      : const <String>[];
  if (parts.length < 2 ||
      parts.any((part) => !RegExp(r'^[0-9a-fA-F]{2}$').hasMatch(part))) {
    return value;
  }
  var result = BigInt.zero;
  for (var index = 0; index < parts.length; index++) {
    result += BigInt.parse(parts[index], radix: 16) << (index * 8);
  }
  return result.toString();
}
