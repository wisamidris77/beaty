import 'dart:convert';
import 'dart:typed_data';

class RecipeStep {
  const RecipeStep(this.id, this.instructions);

  final String id;
  final String instructions;

  Map<String, String> toJson() => {'id': id, 'instructions': instructions};

  factory RecipeStep.fromJson(Map<String, dynamic> json) =>
      RecipeStep(json['id'] as String, json['instructions'] as String);
}

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.steps,
    this.ingredients = '',
    this.photos = const [],
  });

  final String id;
  final String title;
  final String ingredients;
  final List<RecipeStep> steps;
  final List<Uint8List> photos;

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'ingredients': ingredients,
    'steps': steps.map((step) => step.toJson()).toList(),
    'photos': photos.map(base64Encode).toList(),
  };

  factory Recipe.fromJson(Map<String, dynamic> json) => Recipe(
    id: json['id'] as String,
    title: json['title'] as String,
    ingredients: json['ingredients'] as String,
    steps: (json['steps'] as List)
        .map((item) => RecipeStep.fromJson(item as Map<String, dynamic>))
        .toList(),
    photos: (json['photos'] as List)
        .map((item) => base64Decode(item as String))
        .toList(),
  );
}
