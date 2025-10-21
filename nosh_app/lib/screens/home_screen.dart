// lib/screens/home_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../models/ingredient.dart';
import '../services/owned_ingredients_service.dart';
import '../services/product_search_service.dart';
import '../utils/api_config.dart';
import '../widgets/ingredient_tile.dart';
import 'product_list_screen.dart';
import 'cart_screen.dart';
import '../screens/search_delegate.dart';
import '../utils/query_builder.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Ingredient>> _ingredientsFuture;
  final OwnedIngredientsService _ownedService = OwnedIngredientsService();
  Set<String> _owned = {};
  final ProductSearchService _searchService = ProductSearchService(base: apiBase);
 // Android emulator default
  final List _cart = [];

  @override
  void initState() {
    super.initState();
    _ingredientsFuture = _loadIngredients();
    _loadOwned();
  }

  Future<void> _loadOwned() async {
    final s = await _ownedService.load();
    setState(() => _owned = s);
  }

  Future<List<Ingredient>> _loadIngredients() async {
    final raw = await rootBundle.loadString('assets/ingredients_table_json.json');
    final data = json.decode(raw);
    if (data is List) {
      return data.map((e) => Ingredient.fromJson(Map<String, dynamic>.from(e))).toList();
    } else if (data is Map && data.containsKey('ingredients')) {
      final arr = data['ingredients'] as List;
      return arr.map((e) => Ingredient.fromJson(Map<String, dynamic>.from(e))).toList();
    } else {
      throw Exception('Unexpected ingredients JSON structure');
    }
  }

  void _toggleOwned(Ingredient ing) {
    setState(() {
      if (_owned.contains(ing.id)) {
        _owned.remove(ing.id);
      } else {
        _owned.add(ing.id);
      }
    });
    _ownedService.save(_owned);
  }

  void _onBuy(Ingredient ing) async {
    final query = buildQuery(ing);
    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));
    try {
      final products = await _searchService.search(query, num: 10);
      if (!mounted) return;
      Navigator.of(context).pop();
      if (products.isEmpty) {
        _showMessage('No results for "$query"');
        return;
      }
      final added = await Navigator.of(context).push<List>(_wrapPageRoute(ProductListScreen(products: products)));
      if (added != null && added.isNotEmpty) {
        setState(() => _cart.addAll(added));
        _showMessage('${added.length} item(s) added to cart');
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      _showMessage('Search error: $e');
    }
  }

  Route<List> _wrapPageRoute(Widget page) => MaterialPageRoute<List>(builder: (_) => page); // ✅ fixed type

  void _openCart() async {
    final result = await Navigator.of(context).push(_wrapPageRoute(CartScreen(cart: List.from(_cart))));
    if (result == 'cleared') {
      setState(() => _cart.clear());
    }
  }

  void _showMessage(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nosh — Ingredients'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: _openCart,
          ),
          FutureBuilder<List<Ingredient>>(
            future: _ingredientsFuture,
            builder: (context, snap) {
              final items = snap.data ?? [];
              return IconButton(
                icon: const Icon(Icons.search),
                onPressed: () async {
                  final query = await showSearch<String>(context: context, delegate: IngredientSearchDelegate(items));
                  if (query != null && query.isNotEmpty) {
                    final found = items.firstWhere((i) => i.name.toLowerCase().contains(query.toLowerCase()), orElse: () => items.first);
                    _onBuy(found);
                  }
                },
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Ingredient>>(
        future: _ingredientsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text('Error loading ingredients: ${snapshot.error}'));
          final ingredients = snapshot.data!;
          return ListView.separated(
            itemCount: ingredients.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final ing = ingredients[index];
              return IngredientTile(
                ingredient: ing,
                owned: _owned.contains(ing.id),
                onOwnedToggle: (_) => _toggleOwned(ing),
                onBuy: (_) => _onBuy(ing),
              );
            },
          );
        },
      ),
    );
  }
}
