class SimRow {
  final int year;
  final int total;
  final int afterTax;
  final int invested;
  final int gain;
  final int tax;
  final int nisaTotal;
  final int taxableTotal;

  const SimRow({
    required this.year,
    required this.total,
    required this.afterTax,
    required this.invested,
    required this.gain,
    required this.tax,
    required this.nisaTotal,
    required this.taxableTotal,
  });
}

class SimResult {
  final List<SimRow> rows;
  final int? limitMonth;

  const SimResult({required this.rows, this.limitMonth});
}
