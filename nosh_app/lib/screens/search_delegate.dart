// lib/screens/search_delegate.dart
import 'package:flutter/material.dart';
import '../models/ingredient.dart';

class IngredientSearchDelegate extends SearchDelegate<String> {
  final List<Ingredient> ingredients;

  IngredientSearchDelegate(this.ingredients);

  @override
  String get searchFieldLabel => 'Search ingredients';

  @override
  List<Widget>? buildActions(BuildContext context) => [IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, ''));

  @override
  Widget buildResults(BuildContext context) {
    final results = ingredients.where((i) => i.name.toLowerCase().contains(query.toLowerCase())).toList();
    if (results.isEmpty) return const Center(child: Text('No ingredients found'));
    return ListView(
      children: results.map((i) => ListTile(title: Text(i.name), onTap: () => close(context, i.name))).toList(),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = query.isEmpty ? ingredients.take(6).toList() : ingredients.where((i) => i.name.toLowerCase().contains(query.toLowerCase())).toList();
    return ListView(
      children: suggestions.map((i) => ListTile(title: Text(i.name), onTap: () => query = i.name)).toList(),
    );
  }
}
