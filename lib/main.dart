import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/cart/cart_bloc.dart';
import 'screens/registration_screen.dart';

void main() {
  runApp(const NarxpressoApp());
}

class NarxpressoApp extends StatelessWidget {
  const NarxpressoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CartBloc>(
      create: (_) => CartBloc(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Narxpresso',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.brown,
            primary: const Color(0xFF613A28),
          ),
          useMaterial3: true,
        ),
        home: const RegistrationScreen(),
      ),
    );
  }
}
