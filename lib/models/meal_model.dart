// Model class that represents a meal in the nutrition system
class Meal {
  final String name; // Meal name (e.g. Chicken Rice)
  final double calories; // Total calories
  final double protein; // Protein amount in grams
  final double carbs; // Carbohydrates in grams
  final double fats; // Fat in grams
  final double fiber; // Fiber in grams
  final String description; // Optional description of the meal
  final String section; // Meal section (Breakfast, Lunch, etc.)

  Meal({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.fiber,
    this.description = "",
    this.section = "",
  });

  // Creates a copy of the meal with updated values (immutability support)
  Meal copyWith({
    String? name,
    double? calories,
    double? protein,
    double? carbs,
    double? fats,
    double? fiber,
    String? description,
    String? section,
  }) {
    return Meal(
      name: name ?? this.name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fats: fats ?? this.fats,
      fiber: fiber ?? this.fiber,
      description: description ?? this.description,
      section: section ?? this.section,
    );
  }

  // Convert Meal object into JSON format (for storage)
  Map<String, dynamic> toJson() => {
    'name': name,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fats': fats,
    'fiber': fiber,
    'description': description,
    'section': section,
  };

  // Create Meal object from JSON data
  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      name: json['name'],
      calories: (json['calories'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      carbs: (json['carbs'] as num).toDouble(),
      fats: (json['fats'] as num).toDouble(),
      fiber: (json['fiber'] as num).toDouble(),
      description: json['description'] ?? "",
      section: json['section'] ?? "",
    );
  }
}
