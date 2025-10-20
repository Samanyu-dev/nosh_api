import '../models/ingredient.dart';

/// Build a Walmart-friendly search query for an ingredient.
/// Uses name, first alternate name, and display unit if present.
String buildQuery(Ingredient ing) {
  final parts = <String>[];
  if (ing.name.isNotEmpty) parts.add(ing.name);
  if (ing.alternateNames.isNotEmpty) parts.add(ing.alternateNames.first);
  if (ing.displayUnit.isNotEmpty) parts.add(ing.displayUnit);
  return parts.join(' ').trim();
}
