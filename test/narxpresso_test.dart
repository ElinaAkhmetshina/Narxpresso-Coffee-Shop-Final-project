import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narxpresso_app/blocs/cart/cart_bloc.dart';
import 'package:narxpresso_app/blocs/cart/cart_event.dart';
import 'package:narxpresso_app/models/product.dart';
import 'package:narxpresso_app/services/storage_service.dart';

void main() {
  group('Product.fromJson', () {
    test('whole-number price (int in JSON) becomes a double', () {
      final product = Product.fromJson({'id': '1', 'name': 'Latte', 'price': 1200});

      expect(product.price, 1200.0);
      expect(product.price, isA<double>());
    });

    test('decimal price (double in JSON) is kept', () {
      final product = Product.fromJson({'id': '8', 'name': 'Iced Latte', 'price': 1350.5});

      expect(product.price, 1350.5);
    });

    test('MockAPI string id "7" becomes int 7', () {
      final product = Product.fromJson({'id': '7', 'name': 'Matcha Latte', 'price': 1400});

      expect(product.id, 7);
    });

    test('missing fields fall back to safe defaults instead of crashing', () {
      final product = Product.fromJson(<String, dynamic>{});

      expect(product.title, 'Untitled item');
      expect(product.price, 0.0);
      expect(product.rating, 0.0);
      expect(product.reviewCount, 0);
      expect(product.imageUrl, '');
    });

    test('toJson -> fromJson gives back an equal product (Equatable)', () {
      final original = Product.fromJson({
        'id': '2',
        'name': 'Americano',
        'category': 'Black Coffee',
        'description': 'Strong and simple.',
        'price': 650,
        'rating': 4.8,
        'reviewCount': 203,
        'image': 'https://example.com/americano.jpg',
      });

      final restored = Product.fromJson(original.toJson());

      expect(restored, original);
    });
  });

  group('CartBloc', () {
    late CartBloc bloc;
    final latte = Product.fromJson({'id': '1', 'name': 'Latte', 'price': 1200});
    final muffin = Product.fromJson({'id': '11', 'name': 'Chocolate Muffin', 'price': 700});

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      bloc = CartBloc(StorageService(prefs));
    });

    tearDown(() => bloc.close());

    test('starts empty', () {
      expect(bloc.state.count, 0);
      expect(bloc.state.totalPrice, 0);
    });

    test('adding the same product twice increases its quantity', () async {
      bloc.add(AddProductEvent(latte));
      bloc.add(AddProductEvent(latte));

      await expectLater(bloc.stream.map((s) => s.count), emitsInOrder([1, 2]));
      expect(bloc.state.items.length, 1);
      expect(bloc.state.totalPrice, 2400);
    });

    test('total price adds up different products', () async {
      bloc.add(AddProductEvent(latte));
      bloc.add(AddProductEvent(muffin));

      await expectLater(bloc.stream.map((s) => s.totalPrice), emitsInOrder([1200, 1900]));
    });

    test('remove decreases quantity, then removes the line', () async {
      bloc.add(AddProductEvent(latte));
      bloc.add(AddProductEvent(latte));
      bloc.add(const RemoveProductEvent(1));
      bloc.add(const RemoveProductEvent(1));

      await expectLater(bloc.stream.map((s) => s.count), emitsInOrder([1, 2, 1, 0]));
      expect(bloc.state.items, isEmpty);
    });

    test('ClearCartEvent empties the cart', () async {
      bloc.add(AddProductEvent(latte));
      bloc.add(AddProductEvent(muffin));
      bloc.add(const ClearCartEvent());

      await expectLater(bloc.stream.map((s) => s.count), emitsInOrder([1, 2, 0]));
    });
  });
}