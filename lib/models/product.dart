import 'package:equatable/equatable.dart';

/// Narxpresso REST API:
/// https://6b24c1ac2182f670b7834034.mockapi.io/api/v1/coffees

class Product extends Equatable {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String imageUrl;
  final double rating;
  final int reviewCount;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'];

    return Product(
      id: _toInt(json['id']),
      title: _toText(json['name'], fallback: 'Untitled item'),

      price: rawPrice is num ? (json['price'] as num).toDouble() : _toDouble(rawPrice),
      description: _toText(json['description'], fallback: 'No description available.'),
      category: _toText(json['category'], fallback: 'Other'),
      imageUrl: _toText(json['image'], fallback: ''),
      rating: _toDouble(json['rating']),
      reviewCount: _toInt(json['reviewCount']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static String _toText(dynamic value, {required String fallback}) {
    if (value == null) return fallback;
    final text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  String get formattedPrice => formatTenge(price);

  String get deepLink => 'narxoz://store/product/$id';

  List<String> get galleryImages => [imageUrl, imageUrl, imageUrl];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': title,
        'price': price,
        'description': description,
        'category': category,
        'image': imageUrl,
        'rating': rating,
        'reviewCount': reviewCount,
      };

  @override
  List<Object?> get props =>
      [id, title, price, description, category, imageUrl, rating, reviewCount];
}

String formatTenge(double amount) {
  final digits = amount.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return '$buffer ₸';
}
