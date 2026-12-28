import '../../../core/database/database.dart';
import 'pos_cart_line.dart';

class PosCartSynchronizer {
  static String? sync(Map<int, PosCartLine> cart, List<Product> products) {
    final currentById = <int, Product>{
      for (final product in products) product.id: product,
    };
    final removed = <String>[];
    final changed = <String>[];
    for (final entry in cart.entries.toList()) {
      final current = currentById[entry.key];
      if (current == null || !current.isActive) {
        removed.add(entry.value.product.name);
        cart.remove(entry.key);
      } else if (current.price != entry.value.product.price) {
        changed.add(current.name);
        cart[entry.key] = PosCartLine(
          product: current,
          quantity: entry.value.quantity,
        );
      } else if (current.name != entry.value.product.name) {
        cart[entry.key] = PosCartLine(
          product: current,
          quantity: entry.value.quantity,
        );
      }
    }
    return _buildMessage(removed, changed);
  }

  static String? _buildMessage(List<String> removed, List<String> changed) {
    if (removed.isEmpty && changed.isEmpty) return null;
    final messages = <String>[];
    if (removed.isNotEmpty) {
      messages.add('${removed.join(', ')} ditandai habis dan dihapus');
    }
    if (changed.isNotEmpty) {
      messages.add('Harga ${changed.join(', ')} diperbarui');
    }
    return '${messages.join('. ')}.';
  }
}
