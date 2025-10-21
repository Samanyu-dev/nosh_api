import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/ingredient.dart';
import '../utils/api_config.dart';
import '../utils/query_builder.dart';

class ProductSearchService {
  final String baseUrl;

  ProductSearchService({String? base}) : baseUrl = base ?? apiBase;

  /// Search products for a plain query (calls /search?q=...)
  /// returns list of Product
  Future<List<Product>> search(String query, {int num = 5}) async {
    final uri = Uri.parse('$baseUrl/search?q=${Uri.encodeQueryComponent(query)}&num=$num');
    final resp = await http.get(uri);

    if (resp.statusCode != 200) {
      throw Exception('Search failed: ${resp.statusCode} ${resp.reasonPhrase}');
    }

    final Map<String, dynamic> body = jsonDecode(resp.body);
    final List items = body['items'] ?? [];

    final List<Product> products = items.map<Product>((dynamic it) {
      final Map<String, dynamic> map = (it is Map) ? Map<String, dynamic>.from(it) : {};
      // Map fields returned by your server/parser to Product model
      return Product(
        id: (map['id'] ?? map['itemId'] ?? map['url'] ?? map['link'] ?? '').toString(),
        title: (map['title'] ?? map['name'] ?? '').toString(),
        thumbnail: (map['thumbnail'] ?? map['image'] ?? '').toString(),
        price: (map['price'] ?? map['offer_price'] ?? '').toString(),
        url: (map['url'] ?? map['link'] ?? map['productUrl'] ?? '').toString(),
        availability: (map['availability'] ?? '').toString(),
      );
    }).toList();

    return products;
  }

  /// Build and run a /order request for a list of Ingredients
  /// Returns: Map<ingredientName, List<Product>>
  Future<Map<String, List<Product>>> orderMissingIngredients(
      List<Ingredient> ingredients,
      {int perIngredient = 3}) async {
    // Convert Ingredient list to string queries
    final List<String> ingredientQueries = ingredients.map((ing) {
      final q = buildQuery(ing);
      return q.isNotEmpty ? q : (ing.name ?? '');
    }).toList();

    final uri = Uri.parse('$baseUrl/order');
    final resp = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'ingredients': ingredientQueries,
        'perIngredient': perIngredient,
      }),
    );

    if (resp.statusCode != 200) {
      throw Exception('Order endpoint failed: ${resp.statusCode} : ${resp.body}');
    }

    final Map<String, dynamic> resBody = jsonDecode(resp.body);
    final List results = resBody['results'] ?? [];

    final Map<String, List<Product>> out = {};
    for (final r in results) {
      final String ingredient = (r['ingredient'] ?? '').toString();
      final List suggestions = (r['suggestions'] ?? []) as List<dynamic>;
      final List<Product> prods = suggestions.map<Product>((dynamic s) {
        final Map<String, dynamic> m = (s is Map) ? Map<String, dynamic>.from(s) : {};
        return Product(
          id: (m['id'] ?? m['itemId'] ?? m['url'] ?? m['productUrl'] ?? m['link'] ?? '').toString(),
          title: (m['title'] ?? m['name'] ?? '').toString(),
          thumbnail: (m['thumbnail'] ?? m['image'] ?? '').toString(),
          price: (m['price'] ?? m['offer_price'] ?? '').toString(),
          url: (m['productUrl'] ?? m['url'] ?? m['link'] ?? '').toString(),
          availability: (m['availability'] ?? '').toString(),
        );
      }).toList();

      out[ingredient] = prods;
    }

    return out;
  }
}
