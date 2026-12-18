import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/cart/cart_bloc.dart';
import 'blocs/favorites/favorites_cubit.dart';
import 'screens/registration_screen.dart';

void main() {
  runApp(const NarxpressoApp());
}

class NarxpressoApp extends StatelessWidget {
  const NarxpressoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<CartBloc>(create: (_) => CartBloc()),
        BlocProvider<FavoritesCubit>(create: (_) => FavoritesCubit()),
      ],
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
