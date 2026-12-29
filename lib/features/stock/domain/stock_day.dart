class StockVariantDay {
  const StockVariantDay({
    required this.productId,
    required this.productName,
    required this.quantityMade,
    required this.quantitySold,
  });

  final int productId;
  final String productName;
  final int? quantityMade;
  final int quantitySold;

  int? get remaining =>
      quantityMade == null ? null : quantityMade! - quantitySold;
}

class StockDay {
  StockDay({required this.date, required List<StockVariantDay> variants})
    : variants = List.unmodifiable(variants);

  final DateTime date;
  final List<StockVariantDay> variants;

  Iterable<StockVariantDay> get trackedVariants =>
      variants.where((variant) => variant.quantityMade != null);

  int get totalMade =>
      trackedVariants.fold(0, (sum, variant) => sum + variant.quantityMade!);

  int get totalSold =>
      trackedVariants.fold(0, (sum, variant) => sum + variant.quantitySold);

  int get totalRemaining =>
      trackedVariants.fold(0, (sum, variant) => sum + variant.remaining!);
}
