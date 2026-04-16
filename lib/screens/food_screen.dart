import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/global_data.dart';
import '../models/meal_model.dart';
import '../services/storage_service.dart';
import 'add_meal_screen.dart';
import 'all_meals_screen.dart';
import '../lang/app_strings.dart';

// Food tracking screen (meals by sections like breakfast/lunch)

class FoodScreen extends StatefulWidget {
  const FoodScreen({super.key});

  @override
  State<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends State<FoodScreen> {
  final sections = [
    AppStrings.get("breakfast"),
    AppStrings.get("lunch"),
    AppStrings.get("dinner"),
    AppStrings.get("snacks"),
  ];

  String get selectedKey {
    final d = GlobalData.selectedDate;
    return GlobalData.formatDate(d);
  }

  // Load meals and meal library on start

  @override
  void initState() {
    super.initState();
    _loadDailyMeals();
    _loadMealLibrary();
  }

  // Load daily meals from storage

  void _loadDailyMeals() async {
    final loaded = await StorageService.loadDailyMealsMap();
    setState(() => GlobalData.dailyMealsByDate = loaded);
  }

  // Load saved meals library

  void _loadMealLibrary() async {
    final loaded = await StorageService.loadMeals();
    setState(() => GlobalData.mealLibrary = loaded);
  }

  List<Meal> _getMealsForSection(String section) {
    final meals = GlobalData.dailyMealsByDate[selectedKey] ?? [];

    return meals.where((m) => m.section == section).toList();
  }

  // Add selected meal to a section

  void _addMealToSection(Meal meal, String section) async {
    List<Meal> meals = List.from(
      GlobalData.dailyMealsByDate[selectedKey] ?? [],
    );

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

    GlobalData.dailyMealsByDate[selectedKey] = meals;

    setState(() {});

    await StorageService.saveDailyMealsMap(GlobalData.dailyMealsByDate);
  }

  // Date selector for meals

  Widget _datePicker() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              setState(() {
                GlobalData.selectedDate = GlobalData.selectedDate.subtract(
                  const Duration(days: 1),
                );
              });
            },
          ),
          GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: GlobalData.selectedDate,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );

              if (picked != null) {
                setState(() {
                  GlobalData.selectedDate = picked;
                });
              }
            },
            child: Text(
              GlobalData.formatDate(GlobalData.selectedDate),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              setState(() {
                GlobalData.selectedDate = GlobalData.selectedDate.add(
                  const Duration(days: 1),
                );
              });
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get("food")),
        backgroundColor: AppColors.primaryGreen,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddMealScreen()),
              ).then((_) => _loadMealLibrary());
            },
          ),
          IconButton(
            icon: const Icon(Icons.restaurant_menu),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AllMealsScreen()),
              ).then((_) => _loadMealLibrary());
            },
          ),
        ],
      ),

      body: Column(
        children: [
          _datePicker(),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...sections.map((section) {
                  final meals = _getMealsForSection(section);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                section,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkGreen,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.add,
                                  color: AppColors.primaryGreen,
                                ),
                                onPressed: () => _pickMealForSection(section),
                              ),
                            ],
                          ),

                          const Divider(),

                          if (meals.isEmpty)
                            Column(
                              children: [
                                Text(AppStrings.get("no_meals")),
                                TextButton(
                                  onPressed: () => _pickMealForSection(section),
                                  child: Text(AppStrings.get("add_now")),
                                ),
                              ],
                            ),

                          ...meals.map(
                            (meal) => ListTile(
                              title: Text(meal.name),
                              subtitle: Text(
                                "${AppStrings.get("calories")}: ${meal.calories}, "
                                "${AppStrings.get("protein")}: ${meal.protein}, "
                                "${AppStrings.get("carbs")}: ${meal.carbs}, "
                                "${AppStrings.get("fats")}: ${meal.fats}, "
                                "${AppStrings.get("fiber")}: ${meal.fiber}",
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: AppColors.red,
                                ),
                                onPressed: () async {
                                  List<Meal> allMeals = List.from(
                                    GlobalData.dailyMealsByDate[selectedKey] ??
                                        [],
                                  );

                                  allMeals.removeWhere(
                                    (m) =>
                                        m.name == meal.name &&
                                        m.section == meal.section,
                                  );

                                  setState(() {
                                    GlobalData.dailyMealsByDate[selectedKey] =
                                        allMeals;
                                  });

                                  await StorageService.saveDailyMealsMap(
                                    GlobalData.dailyMealsByDate,
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Open dialog to choose meal from library

  void _pickMealForSection(String section) async {
    if (GlobalData.mealLibrary.isEmpty) {
      final go = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(AppStrings.get("no_meals_yet")),
          content: Text(AppStrings.get("create_your_first_meal_now?")),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppStrings.get("cancel")),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(AppStrings.get("create")),
            ),
          ],
        ),
      );

      if (go == true) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddMealScreen()),
        ).then((_) => _loadMealLibrary());
      }

      return;
    }

    final selectedMeal = await showDialog<Meal>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppStrings.get("select_meal")),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            children: GlobalData.mealLibrary.map((meal) {
              return ListTile(
                title: Text(meal.name),
                subtitle: Text(
                  "${AppStrings.get("calories")}: ${meal.calories}, "
                  "${AppStrings.get("protein")}: ${meal.protein}, "
                  "${AppStrings.get("carbs")}: ${meal.carbs}, "
                  "${AppStrings.get("fats")}: ${meal.fats}, "
                  "${AppStrings.get("fiber")}: ${meal.fiber}",
                ),
                onTap: () => Navigator.pop(context, meal),
              );
            }).toList(),
          ),
        ),
      ),
    );

    if (selectedMeal != null) {
      _addMealToSection(selectedMeal, section);
    }
  }
}
