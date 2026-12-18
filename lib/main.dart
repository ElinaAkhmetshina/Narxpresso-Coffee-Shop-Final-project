import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'blocs/cart/cart_bloc.dart';
import 'blocs/favorites/favorites_cubit.dart';
import 'blocs/theme/theme_cubit.dart';
import 'screens/registration_screen.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);
  final isDarkMode = storage.loadDarkMode();

  runApp(NarxpressoApp(storage: storage, initialDarkMode: isDarkMode));
}

class NarxpressoApp extends StatelessWidget {
  final StorageService storage;
  final bool initialDarkMode;

  const NarxpressoApp({
    super.key,
    required this.storage,
    required this.initialDarkMode,
  });

  static const Color _espresso = Color(0xFF613A28);

  ThemeData _lightTheme() => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown, primary: _espresso),
        useMaterial3: true,
      );

  ThemeData _darkTheme() => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.brown,
          brightness: Brightness.dark,
          primary: const Color(0xFF8D5B42),
          onPrimary: Colors.white,
        ),
        useMaterial3: true,
      );

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<CartBloc>(create: (_) => CartBloc()),
        BlocProvider<FavoritesCubit>(create: (_) => FavoritesCubit()),
        BlocProvider<ThemeCubit>(
          create: (_) => ThemeCubit(storage, initialDarkMode: initialDarkMode),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Narxpresso',
            theme: _lightTheme(),
            darkTheme: _darkTheme(),
            themeMode: themeMode,
            home: const RegistrationScreen(),
          );
        },
      ),
    );
  }
}
