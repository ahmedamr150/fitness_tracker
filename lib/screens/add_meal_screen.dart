import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../models/meal_model.dart';
import '../services/storage_service.dart';
import '../models/global_data.dart';
import '../lang/app_strings.dart';

class AddMealScreen extends StatefulWidget {
  const AddMealScreen({super.key});

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  // Key used to validate the form
  final _formKey = GlobalKey<FormState>();
  // Meal input fields
  String name = '';
  double calories = 0;
  double protein = 0;
  double carbs = 0;
  double fats = 0;
  double fiber = 0;
  String description = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // App bar for create meal screen
      appBar: AppBar(
        title: Text(AppStrings.get("create_meal")),
        backgroundColor: AppColors.primaryGreen,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        // Form to validate user input
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Meal name input
              _buildTextField(AppStrings.get("name"), (val) => name = val),
              // Calories input
              _buildNumberField(
                AppStrings.get("calories"),
                (val) => calories = double.tryParse(val) ?? 0,
              ),
              // Protein input
              _buildNumberField(
                AppStrings.get("protein"),
                (val) => protein = double.tryParse(val) ?? 0,
              ),
              // Carbs input
              _buildNumberField(
                AppStrings.get("carbs"),
                (val) => carbs = double.tryParse(val) ?? 0,
              ),
              // Fats input
              _buildNumberField(
                AppStrings.get("fats"),
                (val) => fats = double.tryParse(val) ?? 0,
              ),
              // Fiber input
              _buildNumberField(
                AppStrings.get("fiber"),
                (val) => fiber = double.tryParse(val) ?? 0,
              ),
              // Description input
              _buildTextField(
                AppStrings.get("description"),
                (val) => description = val,
              ),
              const SizedBox(height: 20),
              // Save button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                ),
                onPressed: () async {
                  // Validate form before saving
                  if (_formKey.currentState!.validate()) {
                    // Create new meal object
                    Meal newMeal = Meal(
                      name: name.trim(),
                      calories: calories,
                      protein: protein,
                      carbs: carbs,
                      fats: fats,
                      fiber: fiber,
                      description: description.trim(),
                      section: '',
                    );

                    // Add meal to global library
                    GlobalData.mealLibrary.add(newMeal);
                    // Save to local storage
                    await StorageService.saveMeals(GlobalData.mealLibrary);
                    // Go back to previous screen
                    Navigator.pop(context);
                  }
                },
                child: Text(AppStrings.get("save_meal")),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Reusable text input field (for strings)
  Widget _buildTextField(String label, Function(String) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        // Validation for empty input
        validator: (val) {
          // الاسم بس هو اللي required
          if (label == AppStrings.get("name")) {
            if (val == null || val.trim().isEmpty) {
              return "${AppStrings.get("please_enter")} $label";
            }
          }
          return null;
        },
        onChanged: onChanged,
      ),
    );
  }

  /// Reusable number input field (for numeric values)
  Widget _buildNumberField(String label, Function(String) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
        // Validation for empty numeric input
        validator: (val) => null,
        onChanged: onChanged,
      ),
    );
  }
}
