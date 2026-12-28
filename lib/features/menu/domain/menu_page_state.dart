import '../../../core/database/database.dart';

class MenuPageState {
  const MenuPageState({
    required this.products,
    required this.availableCount,
    required this.unavailableCount,
  });

  factory MenuPageState.fromProducts(List<Product> products) {
    final available = products.where((product) => product.isActive).length;
    return MenuPageState(
      products: products,
      availableCount: available,
      unavailableCount: products.length - available,
    );
  }

  final List<Product> products;
  final int availableCount;
  final int unavailableCount;
  bool get allUnavailable =>
      products.isNotEmpty && unavailableCount == products.length;
}
