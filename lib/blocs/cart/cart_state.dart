import 'package:equatable/equatable.dart';

import '../../models/cart_item.dart';

/// The complete, immutable state of the cart.
class CartState extends Equatable {
  final List<CartItem> items;
  final double totalPrice;
  final int count; // total number of pieces (shown in the AppBar badge)

  const CartState({
    required this.items,
    required this.totalPrice,
    required this.count,
  });

  /// Empty cart when the app starts.
  const CartState.initial()
      : items = const [],
        totalPrice = 0,
        count = 0;

  /// Builds a state from the items and calculates the totals,
  /// so totalPrice and count can never get out of sync with items.
  factory CartState.fromItems(List<CartItem> items) {
    final total = items.fold<double>(0, (sum, item) => sum + item.subtotal);
    final count = items.fold<int>(0, (sum, item) => sum + item.quantity);
    return CartState(
      items: List.unmodifiable(items), // nobody can change this list later
      totalPrice: total,
      count: count,
    );
  }

  /// How many pieces of one product are in the cart (0 if none).
  int quantityOf(int productId) {
    for (final item in items) {
      if (item.product.id == productId) return item.quantity;
    }
    return 0;
  }

  @override
  List<Object?> get props => [items, totalPrice, count];
}
