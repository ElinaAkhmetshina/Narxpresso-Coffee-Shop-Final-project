import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/cart_item.dart';
import '../../services/storage_service.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final StorageService _storage;

  CartBloc(this._storage, {List<CartItem> initialItems = const []})
      : super(CartState.fromItems(initialItems)) {
    on<AddProductEvent>(_onAddProduct);
    on<RemoveProductEvent>(_onRemoveProduct);
    on<ClearCartEvent>(_onClearCart);
  }

  @override
  void onChange(Change<CartState> change) {
    super.onChange(change);
    _storage.saveCart(change.nextState.items);
  }

  void _onAddProduct(AddProductEvent event, Emitter<CartState> emit) {
    final items = List<CartItem>.of(state.items);
    final index = items.indexWhere((item) => item.product.id == event.product.id);

    if (index == -1) {
      items.add(CartItem(product: event.product, quantity: 1));
    } else {
      items[index] = items[index].copyWith(quantity: items[index].quantity + 1); // +1
    }

    emit(CartState.fromItems(items));
  }

  void _onRemoveProduct(RemoveProductEvent event, Emitter<CartState> emit) {
    final items = List<CartItem>.of(state.items);
    final index = items.indexWhere((item) => item.product.id == event.productId);
    if (index == -1) return;

    final current = items[index];
    if (current.quantity > 1) {
      items[index] = current.copyWith(quantity: current.quantity - 1); // −1
    } else {
      items.removeAt(index);
    }

    emit(CartState.fromItems(items));
  }

  void _onClearCart(ClearCartEvent event, Emitter<CartState> emit) {
    emit(const CartState.initial());
  }
}
