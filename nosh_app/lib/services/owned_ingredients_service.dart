// lib/services/owned_ingredients_service.dart
import 'package:shared_preferences/shared_preferences.dart';

class OwnedIngredientsService {
  static const _key = 'owned_ingredients_v1';

  Future<Set<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? <String>[];
    return list.toSet();
  }

  Future<void> save(Set<String> owned) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, owned.toList());
  }
}
