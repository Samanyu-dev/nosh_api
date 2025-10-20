// lib/services/product_search_service.dart
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductSearchService {
  // Default base points to local proxy for Android emulator.
  // Change to your deployed proxy for real-device testing.
  final String base;

  ProductSearchService({required this.base});

  /// Searches the proxy. If useMock == true, loads from assets/mock_walmart_results.json
  Future<List<Product>> search(String query, {int num = 10, bool useMock = false}) async {
    if (useMock) {
      final raw = await rootBundle.loadString('assets/mock_walmart_results.json');
      final Map<String, dynamic> body = json.decode(raw);
      final List<dynamic> items = body['items'] ?? [];
      return items.map((e) => Product.fromMap(Map<String, dynamic>.from(e))).toList();
    }

    final uri = Uri.parse('$base/search').replace(queryParameters: {
      'q': query,
      'num': num.toString(),
    });

    final resp = await http.get(uri).timeout(const Duration(seconds: 20));
    if (resp.statusCode != 200) {
      throw Exception('Search failed: ${resp.statusCode} ${resp.body}');
    }
    final Map<String, dynamic> body = json.decode(resp.body);
    final List<dynamic> items = body['items'] ?? [];
    return items.map((e) => Product.fromMap(Map<String, dynamic>.from(e))).toList();
  }
}
