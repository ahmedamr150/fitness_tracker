import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/global_data.dart';
import '../models/meal_model.dart';
import '../services/storage_service.dart';
import '../lang/app_strings.dart';

/// Enum used for sorting meals
enum SortType { name, calories, protein }

class AllMealsScreen extends StatefulWidget {
  const AllMealsScreen({super.key});

  @override
  State<AllMealsScreen> createState() => _AllMealsScreenState();
}

class _AllMealsScreenState extends State<AllMealsScreen> {
  // Current search input
  String searchQuery = "";
  // Current selected sorting type
  SortType currentSort = SortType.name;

  @override
  void initState() {
    super.initState();
    _loadMeals(); // Load meals from storage when screen starts
  }

  /// Load meals from local storage

  void _loadMeals() async {
    final loaded = await StorageService.loadMeals();
    setState(() => GlobalData.mealLibrary = loaded);
  }

  // ================= FILTER + SORT =================

  /// Returns filtered and sorted meal list
  List<Meal> _processedMeals() {
    // Filter meals by search query
    List<Meal> meals = GlobalData.mealLibrary.where((meal) {
      return meal.name.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    // Sort meals based on selected type
    switch (currentSort) {
      case SortType.calories:
        meals.sort((a, b) => b.calories.compareTo(a.calories));
        break;
      case SortType.protein:
        meals.sort((a, b) => b.protein.compareTo(a.protein));
        break;
      case SortType.name:
        meals.sort((a, b) => a.name.compareTo(b.name));
        break;
    }

    return meals;
  }

  // ================= DELETE MEAL =================

  /// Delete meal after confirmation dialog
  void _deleteMeal(Meal meal) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppStrings.get("delete_meal")),
        content: Text(AppStrings.get("delete_meal_confirm")),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.get("cancel")),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.get("delete")),
          ),
        ],
      ),
    );

    // If user confirms deletion
    if (confirm == true) {
      setState(() {
        GlobalData.mealLibrary.remove(meal);
      });
      await StorageService.saveMeals(GlobalData.mealLibrary);
    }
  }

  // ================= EDIT MEAL =================
  /// Edit existing meal data
  void _editMeal(Meal meal) async {
    // Controllers for editing fields
    TextEditingController nameController = TextEditingController(
      text: meal.name,
    );
    TextEditingController calController = TextEditingController(
      text: meal.calories.toString(),
    );
    TextEditingController proteinController = TextEditingController(
      text: meal.protein.toString(),
    );
    TextEditingController carbsController = TextEditingController(
      text: meal.carbs.toString(),
    );
    TextEditingController fatsController = TextEditingController(
      text: meal.fats.toString(),
    );
    TextEditingController fiberController = TextEditingController(
      text: meal.fiber.toString(),
    );

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppStrings.get("edit_meal")),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _field(nameController, AppStrings.get("name")),
              _field(calController, AppStrings.get("calories")),
              _field(proteinController, AppStrings.get("protein")),
              _field(carbsController, AppStrings.get("carbs")),
              _field(fatsController, AppStrings.get("fats")),
              _field(fiberController, AppStrings.get("fiber")),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.get("cancel")),
          ),
          TextButton(
            onPressed: () async {
              int index = GlobalData.mealLibrary.indexOf(meal);

              // Update meal with new values
              setState(() {
                GlobalData.mealLibrary[index] = meal.copyWith(
                  name: nameController.text,
                  calories: double.tryParse(calController.text),
                  protein: double.tryParse(proteinController.text),
                  carbs: double.tryParse(carbsController.text),
                  fats: double.tryParse(fatsController.text),
                  fiber: double.tryParse(fiberController.text),
                );
              });

              await StorageService.saveMeals(GlobalData.mealLibrary);
              Navigator.pop(context);
            },
            child: Text(AppStrings.get("save")),
          ),
        ],
      ),
    );
  }

  /// Reusable text field for edit dialog
  Widget _field(TextEditingController c, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: c,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  // ================= ADD TO DAILY =================

  /// Add selected meal to daily tracking list
  void _addToDaily(Meal meal) async {
    String? section = await showDialog<String>(
      context: context,
      builder: (_) => SimpleDialog(
        title: Text(AppStrings.get("select_section")),
        children: ["Breakfast", "Lunch", "Dinner", "Snacks"]
            .map(
              (s) => SimpleDialogOption(
                onPressed: () => Navigator.pop(context, s),
                child: Text(s),
              ),
            )
            .toList(),
      ),
    );

    if (section != null) {
      final d = GlobalData.selectedDate;
      String key = GlobalData.formatDate(d);
      // Get existing meals for selected date
      List<Meal> meals = GlobalData.dailyMealsByDate[key] ?? [];

      // Add new meal entry
      meals.add(
        Meal(
          name: meal.name,
          calories: meal.calories,
          protein: meal.protein,
          carbs: meal.carbs,
          fats: meal.fats,
          fiber: meal.fiber,
          description: meal.description,
          section: section,
        ),
      );

      GlobalData.dailyMealsByDate[key] = meals;

      await StorageService.saveDailyMealsMap(GlobalData.dailyMealsByDate);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(AppStrings.get("added_to_daily"))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final meals = _processedMeals();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get("all_meals")),
        backgroundColor: AppColors.primaryGreen,
      ),

      body: Column(
        children: [
          // ================= SEARCH FIELD =================
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: AppStrings.get("search_meals"),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onChanged: (value) => setState(() => searchQuery = value),
            ),
          ),

          // ================= MEALS LIST =================
          Expanded(
            child: meals.isEmpty
                ? Center(child: Text(AppStrings.get("no_meals_found")))
                : ListView.builder(
                    itemCount: meals.length,
                    itemBuilder: (_, i) {
                      final meal = meals[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: ListTile(
                          title: Text(meal.name),
                          // Display nutrition info
                          subtitle: Text(
                            "${AppStrings.get("calories")}: ${meal.calories} | "
                            "${AppStrings.get("protein")}: ${meal.protein} | "
                            "${AppStrings.get("carbs")}: ${meal.carbs} | "
                            "${AppStrings.get("fats")}: ${meal.fats} | "
                            "${AppStrings.get("fiber")}: ${meal.fiber}",
                          ),
                          // Action buttons
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: AppColors.primaryGreen,
                                ),
                                onPressed: () => _editMeal(meal),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.add,
                                  color: AppColors.primaryGreen,
                                ),
                                onPressed: () => _addToDaily(meal),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: AppColors.red,
                                ),
                                onPressed: () => _deleteMeal(meal),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
