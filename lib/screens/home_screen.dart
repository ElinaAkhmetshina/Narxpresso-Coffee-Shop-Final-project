import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/cart/cart_bloc.dart';
import '../blocs/cart/cart_event.dart';
import '../blocs/favorites/favorites_cubit.dart';
import '../blocs/theme/theme_cubit.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/product_image.dart';
import 'product_detail_screen.dart';
import 'product_feed_view.dart';
import 'registration_screen.dart';

class HomeScreen extends StatefulWidget {
  final String fullName;
  final String email;
  final String role;

  const HomeScreen({
    super.key,
    required this.fullName,
    required this.email,
    required this.role,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final ApiService _api = ApiService();
  List<Product> _products = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProducts(showSpinner: false);
  }

  Future<void> _loadProducts({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final products = await _api.fetchProducts();
      if (!mounted) return;
      setState(() {
        _products = products;
        _isLoading = false;
        _errorMessage = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    }
  }

  Future<void> _openDetails(Product product) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> tabs = [
      ProductFeedView(
        products: _products,
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        onRefresh: () => _loadProducts(showSpinner: false),
        onRetry: () => _loadProducts(),
        onProductTap: _openDetails,
      ),

      _buildFavoritesTab(),

      _buildProfileTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentIndex == 0
            ? 'Narxpresso Menu'
            : _currentIndex == 1
                ? 'Favorites'
                : 'User Profile'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: const [
          CartBadgeButton(),
          SizedBox(width: 4),
        ],
      ),
      body: tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.local_cafe), label: 'Menu'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'Favorites'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildFavoritesTab() {
    final favoriteIds = context.watch<FavoritesCubit>().state;
    final favorites = _products.where((p) => favoriteIds.contains(p.id)).toList();

    if (favorites.isEmpty) {
      return const Center(
        child: Text(
          'No favorites yet!\nOpen a drink and tap the bookmark icon.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: favorites.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final product = favorites[index];
        return Card(
          elevation: 2,
          child: ListTile(
            contentPadding: const EdgeInsets.all(10),
            leading: Hero(
              tag: 'product_image_${product.id}',
              child: SizedBox(
                width: 50,
                height: 50,
                child: ProductImage(url: product.imageUrl, iconSize: 20),
              ),
            ),
            title: Text(
              product.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(product.formattedPrice),
            trailing: IconButton(
              tooltip: 'Remove from favorites',
              icon: const Icon(Icons.bookmark_remove_outlined),
              onPressed: () => context.read<FavoritesCubit>().toggle(product.id),
            ),
            onTap: () => _openDetails(product),
          ),
        );
      },
    );
  }

  Widget _buildProfileTab() {
    final scheme = Theme.of(context).colorScheme;

    final isDarkMode = context.watch<ThemeCubit>().state == ThemeMode.dark;

    return ListView(
      padding: const EdgeInsets.all(24.0),
      children: [
        Center(
          child: CircleAvatar(
            radius: 50,
            backgroundColor: scheme.primary,
            child: Icon(Icons.person, size: 50, color: scheme.onPrimary),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          widget.fullName,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          widget.email,
          textAlign: TextAlign.center,
          style: TextStyle(color: scheme.outline, fontSize: 16),
        ),
        const SizedBox(height: 16),
        Center(child: Chip(label: Text('Role: ${widget.role}'))),
        const SizedBox(height: 24),

        Card(
          child: SwitchListTile(
            secondary: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode),
            title: const Text('Dark Mode'),
            subtitle: const Text('Saved on this device'),
            value: isDarkMode,
            onChanged: (value) => context.read<ThemeCubit>().setDarkMode(value),
          ),
        ),
        const SizedBox(height: 32),

        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: () {
            context.read<CartBloc>().add(const ClearCartEvent());
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const RegistrationScreen()),
              (route) => false,
            );
          },
          icon: const Icon(Icons.logout),
          label: const Text('Log Out'),
        ),
      ],
    );
  }
}
