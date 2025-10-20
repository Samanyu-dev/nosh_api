// lib/models/product.dart
class Product {
  final String id;
  final String title;
  final String thumbnail;
  final String price;
  final String url;
  final String availability;

  Product({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.price,
    required this.url,
    required this.availability,
  });

  factory Product.fromMap(Map<String, dynamic> m) {
    return Product(
      id: m['id']?.toString() ?? '',
      title: m['title']?.toString() ?? '',
      thumbnail: m['thumbnail']?.toString() ?? '',
      price: m['price']?.toString() ?? '',
      url: m['url']?.toString() ?? '',
      availability: m['availability']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'thumbnail': thumbnail,
        'price': price,
        'url': url,
        'availability': availability,
      };
}
