// lib/widgets/ingredient_tile.dart
import 'package:flutter/material.dart';
import '../models/ingredient.dart';

typedef OnOwnedToggle = void Function(Ingredient ing);
typedef OnBuy = void Function(Ingredient ing);

class IngredientTile extends StatelessWidget {
  final Ingredient ingredient;
  final bool owned;
  final OnOwnedToggle onOwnedToggle;
  final OnBuy onBuy;

  const IngredientTile({
    super.key,
    required this.ingredient,
    required this.owned,
    required this.onOwnedToggle,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(child: Text(ingredient.name.isNotEmpty ? ingredient.name[0].toUpperCase() : '?')),
      title: Text(ingredient.name),
      subtitle: Text('${ingredient.ingredientType} • ${ingredient.displayUnit}'),
      trailing: Wrap(
        spacing: 8,
        children: [
          ElevatedButton(
            onPressed: () => onBuy(ingredient),
            child: const Text('Buy'),
          ),
          IconButton(
            icon: Icon(owned ? Icons.check_box : Icons.check_box_outline_blank),
            onPressed: () => onOwnedToggle(ingredient),
          ),
        ],
      ),
    );
  }
}
