import 'package:equatable/equatable.dart';

import 'product.dart';

/// One line in the cart: a product and how many of it.
class CartItem extends Equatable {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});

  double get subtotal => product.price * quantity;

  /// Immutable update: returns a NEW CartItem instead of changing this one.
  CartItem copyWith({int? quantity}) {
    return CartItem(product: product, quantity: quantity ?? this.quantity);
  }

  @override
  List<Object?> get props => [product, quantity];
}
