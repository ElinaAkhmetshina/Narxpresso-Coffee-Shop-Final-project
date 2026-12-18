import 'package:equatable/equatable.dart';

import 'product.dart';

class CartItem extends Equatable {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});

  double get subtotal => product.price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(product: product, quantity: quantity ?? this.quantity);
  }

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'quantity': quantity,
      };

  static CartItem? fromJson(Map<String, dynamic> json) {
    final productJson = json['product'];
    final quantity = json['quantity'];
    if (productJson is! Map<String, dynamic> || quantity is! num || quantity <= 0) {
      return null;
    }
    return CartItem(
      product: Product.fromJson(productJson),
      quantity: quantity.toInt(),
    );
  }

  @override
  List<Object?> get props => [product, quantity];
}
