import 'package:equatable/equatable.dart';

import '../../models/product.dart';

/// Events = things that HAPPENED in the UI.
/// Screens never change the cart directly; they only add events.
abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

/// "Add to Cart" / "+" was tapped.
class AddProductEvent extends CartEvent {
  final Product product;

  const AddProductEvent(this.product);

  @override
  List<Object?> get props => [product];
}

/// "−" was tapped on a cart line (removes one piece).
class RemoveProductEvent extends CartEvent {
  final int productId;

  const RemoveProductEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}

/// "Clear All" was tapped (also used on Log Out).
class ClearCartEvent extends CartEvent {
  const ClearCartEvent();
}
