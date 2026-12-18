import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/cart/cart_bloc.dart';
import '../screens/cart_screen.dart';

/// AppBar cart icon with a live counter.
/// Used on BOTH the Home and the Detail screen: adding an item on one
/// screen updates the badge on every screen at once.
class CartBadgeButton extends StatelessWidget {
  const CartBadgeButton({super.key});

  @override
  Widget build(BuildContext context) {
    // context.watch inside build(): SUBSCRIBES this widget to the CartBloc,
    // so it rebuilds automatically every time the cart state changes.
    final count = context.watch<CartBloc>().state.count;

    return IconButton(
      tooltip: 'Open cart',
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CartScreen()),
      ),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}
