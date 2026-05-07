String fmtYen(int v) {
  final abs = v.abs();
  String str;
  if (abs >= 100000000) {
    str = '${(abs / 100000000).toStringAsFixed(2)}億円';
  } else if (abs >= 10000) {
    str = '${(abs / 10000).round()}万円';
  } else {
    str = '$abs円';
  }
  return v < 0 ? '-$str' : str;
}

String fmtMan(double v) {
  final abs = v.abs();
  if (abs >= 100000000) return '${(v / 100000000).toStringAsFixed(1)}億';
  return '${(v / 10000).round()}万';
}

String fmtShort(int v) {
  if (v.abs() >= 10000) return '${(v / 10000).round()}万円';
  return '$v円';
}
