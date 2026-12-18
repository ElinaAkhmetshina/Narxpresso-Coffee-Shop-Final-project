import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/cart_item.dart';
import 'cart_event.dart';
import 'cart_state.dart';

/// Centralized cart store: every screen reads and changes the cart
/// through this ONE bloc, so they always show the same data.
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState.initial()) {
    on<AddProductEvent>(_onAddProduct);
    on<RemoveProductEvent>(_onRemoveProduct);
    on<ClearCartEvent>(_onClearCart);
  }

  void _onAddProduct(AddProductEvent event, Emitter<CartState> emit) {
    // Copy the list: states are immutable, we never edit the old one.
    final items = List<CartItem>.of(state.items);
    final index = items.indexWhere((item) => item.product.id == event.product.id);

    if (index == -1) {
      items.add(CartItem(product: event.product, quantity: 1)); // new line
    } else {
      items[index] = items[index].copyWith(quantity: items[index].quantity + 1); // +1
    }

    emit(CartState.fromItems(items));
  }

  void _onRemoveProduct(RemoveProductEvent event, Emitter<CartState> emit) {
    final items = List<CartItem>.of(state.items);
    final index = items.indexWhere((item) => item.product.id == event.productId);
    if (index == -1) return; // nothing to remove

    final current = items[index];
    if (current.quantity > 1) {
      items[index] = current.copyWith(quantity: current.quantity - 1); // −1
    } else {
      items.removeAt(index); // last piece -> remove the whole line
    }

    emit(CartState.fromItems(items));
  }

  void _onClearCart(ClearCartEvent event, Emitter<CartState> emit) {
    emit(const CartState.initial());
  }
}
