class Ingredient {
  final String id;
  final String name;
  final String displayUnit;
  final String ingredientType;
  final List<String> alternateNames;

  Ingredient({
    required this.id,
    required this.name,
    required this.displayUnit,
    required this.ingredientType,
    required this.alternateNames,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    final alt = <String>[];
    if (json['alternateNames'] is List) {
      for (final a in json['alternateNames']) {
        if (a is String) alt.add(a);
      }
    }
    return Ingredient(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      displayUnit: (json['displayUnit'] ?? '').toString(),
      ingredientType: (json['ingredientType'] ?? '').toString(),
      alternateNames: alt,
    );
  }
}
