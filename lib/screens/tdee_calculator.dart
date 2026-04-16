import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/global_data.dart';
import '../services/storage_service.dart';
import '../lang/app_strings.dart';

// This screen calculates BMR, TDEE, and daily macronutrient goals

class TDEECalculatorScreen extends StatefulWidget {
  const TDEECalculatorScreen({super.key});

  @override
  State<TDEECalculatorScreen> createState() => _TDEECalculatorScreenState();
}

class _TDEECalculatorScreenState extends State<TDEECalculatorScreen> {
  String gender = "male";
  int age = 25;
  double weight = 70;
  double height = 170;
  double bodyFat = 20;

  String formula = "Mifflin";
  String goal = "Maintain";
  String dietType = "Balanced";

  double activityMultiplier = 1.2;

  final Map<double, String> activityLevels = {
    1.2: "No Exercise",
    1.3: "3 times/week",
    1.4: "4 times/week",
    1.5: "5 times/week",
    1.6: "6 times/week",
    1.7: "5 times (High Intensity)",
    1.8: "Everyday",
    1.9: "Everyday (High Intensity)",
    2.0: "Twice Daily",
    2.2: "Hard Job + Training",
  };

  double bmr = 0;
  double tdee = 0;
  double targetCalories = 0;
  String recommendation = "";

  // ================= CALC =================
  // Calculate BMR, TDEE, calories, and macronutrients based on user input

  void _calculateTDEE() {
    double calculatedBMR = 0;

    // ===== BMR =====
    if (formula == "Mifflin") {
      calculatedBMR = (gender == "male")
          ? (10 * weight) + (6.25 * height) - (5 * age) + 5
          : (10 * weight) + (6.25 * height) - (5 * age) - 161;
    } else if (formula == "Harris") {
      calculatedBMR = (gender == "male")
          ? 66.47 + (13.75 * weight) + (5.003 * height) - (6.755 * age)
          : 655.1 + (9.563 * weight) + (1.850 * height) - (4.676 * age);
    } else {
      double leanMass = weight * (1 - bodyFat / 100);
      calculatedBMR = 370 + (21.6 * leanMass);
    }

    double calculatedTDEE = calculatedBMR * activityMultiplier;

    // ===== TARGET CALORIES =====
    double finalCalories = calculatedTDEE;

    if (goal == "Cut") {
      finalCalories -= 500;
    } else if (goal == "Bulk") {
      finalCalories += 300;
    }

    // ===== MACROS =====
    double protein, fats, carbs;

    // PROTEIN
    if (goal == "Cut") {
      protein = weight * 2.2;
    } else if (goal == "Bulk") {
      protein = weight * 1.8;
    } else {
      protein = weight * 2.0;
    }

    if (dietType == "High Protein") {
      protein += weight * 0.3;
    }

    // FAT %
    double fatPercent = goal == "Cut" ? 0.20 : 0.25;

    if (dietType == "Low Carb") {
      fatPercent += 0.1;
    }

    fats = (finalCalories * fatPercent) / 9;

    // CARBS
    carbs = (finalCalories - (protein * 4 + fats * 9)) / 4;

    if (carbs < 0) carbs = 0;

    // ===== RECOMMEND =====
    if (bodyFat > 25) {
      recommendation = "🔥 Cutting أفضل";
    } else if (bodyFat < 12) {
      recommendation = "💪 Bulking أفضل";
    } else {
      recommendation = "⚖️ Maintain مناسب";
    }

    setState(() {
      bmr = calculatedBMR;
      tdee = calculatedTDEE;
      targetCalories = finalCalories;

      GlobalData.proteinGoal = protein;
      GlobalData.fatsGoal = fats;
      GlobalData.carbsGoal = carbs;
    });
  }

  // ================= SAVE =================
  // Save calculated nutrition goals for the current date

  void _saveGoal() async {
    final now = DateTime.now();
    final key =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    GlobalData.tdee = targetCalories;
    GlobalData.isGoalSet = true;

    await StorageService.saveGoalsByDate(key, {
      "calories": targetCalories,
      "protein": GlobalData.proteinGoal,
      "carbs": GlobalData.carbsGoal,
      "fats": GlobalData.fatsGoal,
      "fiber": 30,
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(AppStrings.get("smart_goal_saved"))));
  }

  // ================= UI =================
  // Reusable input field for numeric values

  Widget _input(String label, Function(String) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label),
        onChanged: onChanged,
      ),
    );
  }

  // Reusable dropdown widget

  Widget _dropdown<T>(
    String title,
    T value,
    List<DropdownMenuItem<T>> items,
    Function(T?) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(title),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              items: items,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  // Display calculation results and macros

  Widget _result() {
    if (tdee == 0) return const SizedBox();

    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text("${AppStrings.get("bmr")}: ${bmr.toStringAsFixed(0)}"),

          const SizedBox(height: 5),

          Text("${AppStrings.get("tdee_label")}: ${tdee.toStringAsFixed(0)}"),

          const SizedBox(height: 5),

          Text(
            "${AppStrings.get("target_calories")}: ${targetCalories.toStringAsFixed(0)}",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),

          const SizedBox(height: 10),

          Text(recommendation),

          const SizedBox(height: 10),

          // 🔥 MACROSText(
          Column(
            children: [
              Text(
                "${AppStrings.get("protein")}: ${GlobalData.proteinGoal.toStringAsFixed(0)} g",
              ),
              Text(
                "${AppStrings.get("carbs")}: ${GlobalData.carbsGoal.toStringAsFixed(0)} g",
              ),
              Text(
                "${AppStrings.get("fats")}: ${GlobalData.fatsGoal.toStringAsFixed(0)} g",
              ),
            ],
          ),
          const SizedBox(height: 10),

          ElevatedButton(
            onPressed: _saveGoal,
            child: const Text("Set as Smart Goal"),
          ),
        ],
      ),
    );
  }

  // ================= BUILD =================
  // Build the UI of the TDEE calculator screen

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get("tdee_calculator")),
        backgroundColor: AppColors.primaryGreen,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(AppStrings.get("what_is_tdee")),
                  content: Text(AppStrings.get("tdee_info_text")),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(AppStrings.get("ok")),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _dropdown(AppStrings.get("gender"), gender, [
            DropdownMenuItem(
              value: "male",
              child: Text(AppStrings.get("male")),
            ),
            DropdownMenuItem(
              value: "female",
              child: Text(AppStrings.get("female")),
            ),
          ], (v) => setState(() => gender = v!)),

          _input(AppStrings.get("age"), (v) => age = int.tryParse(v) ?? 0),
          _input(
            AppStrings.get("weight"),
            (v) => weight = double.tryParse(v) ?? 0,
          ),
          _input(
            AppStrings.get("height"),
            (v) => height = double.tryParse(v) ?? 0,
          ),

          _dropdown(AppStrings.get("formula"), formula, [
            DropdownMenuItem(value: "Mifflin", child: Text("Mifflin")),
            DropdownMenuItem(value: "Harris", child: Text("Harris")),
            DropdownMenuItem(value: "Katch", child: Text("Katch")),
          ], (v) => setState(() => formula = v!)),

          if (formula == "Katch")
            _input(
              AppStrings.get("body_fat"),
              (v) => bodyFat = double.tryParse(v) ?? 0,
            ),

          _dropdown(
            AppStrings.get("activity"),
            activityMultiplier,
            activityLevels.entries
                .map(
                  (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
                )
                .toList(),
            (v) => setState(() => activityMultiplier = v!),
          ),

          _dropdown(AppStrings.get("goal"), goal, [
            DropdownMenuItem(value: "Cut", child: Text(AppStrings.get("cut"))),
            DropdownMenuItem(
              value: "Maintain",
              child: Text(AppStrings.get("maintain")),
            ),
            DropdownMenuItem(
              value: "Bulk",
              child: Text(AppStrings.get("bulk")),
            ),
          ], (v) => setState(() => goal = v!)),

          _dropdown(
            AppStrings.get("diet_type"),
            dietType,
            [
              DropdownMenuItem(
                value: "Balanced",
                child: Text(AppStrings.get("balanced")),
              ),
              DropdownMenuItem(
                value: "High Protein",
                child: Text(AppStrings.get("high_protein")),
              ),
              DropdownMenuItem(
                value: "Low Carb",
                child: Text(AppStrings.get("low_carb")),
              ),
            ],
            (v) => setState(() => dietType = v!),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: _calculateTDEE,
            child: Text(AppStrings.get("calculate")),
          ),

          _result(),
        ],
      ),
    );
  }
}
