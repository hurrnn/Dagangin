enum StockDateSelection {
  today('Hari ini', 0),
  tomorrow('Besok', 1);

  const StockDateSelection(this.label, this.dayOffset);

  final String label;
  final int dayOffset;

  String get pageTitle => 'Stok $label';

  DateTime dateFrom(DateTime date) =>
      DateTime(date.year, date.month, date.day + dayOffset);
}
