// lib/utils/query_builder.dart
import '../models/ingredient.dart';

/// Build a Walmart-friendly search query for an ingredient.
/// Uses name, first alternate name, and display unit if present.
String buildQuery(Ingredient ing) {
  final parts = <String>[];
  final name = ing.name ?? '';
  final alt = (ing.alternateNames != null && ing.alternateNames!.isNotEmpty)
      ? ing.alternateNames!.first
      : '';
  final displayUnit = ing.displayUnit ?? '';

  if (name.isNotEmpty) parts.add(name);
  if (alt.isNotEmpty) parts.add(alt);
  if (displayUnit.isNotEmpty) parts.add(displayUnit);

  return parts.join(' ').trim();
}
