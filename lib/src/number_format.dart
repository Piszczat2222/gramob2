String formatNumber(num value) {
  if (value.isNaN || value.isInfinite) {
    return '0';
  }

  final sign = value < 0 ? '-' : '';
  final absValue = value.abs();
  const suffixes = <String>['', 'K', 'M', 'B', 'T'];

  var scaled = absValue.toDouble();
  var suffixIndex = 0;
  while (scaled >= 1000 && suffixIndex < suffixes.length - 1) {
    scaled /= 1000;
    suffixIndex++;
  }

  if (suffixIndex == 0) {
    return '$sign${scaled.floor()}';
  }

  final decimals = scaled >= 100
      ? 0
      : scaled >= 10
          ? 1
          : 2;
  return '$sign${scaled.toStringAsFixed(decimals)}${suffixes[suffixIndex]}';
}

String formatTile(int value) {
  if (value < 1000) {
    return '$value';
  }
  return formatNumber(value);
}
