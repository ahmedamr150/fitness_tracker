import 'dart:math';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../lang/app_strings.dart';

class BodyFatScreen extends StatefulWidget {
  const BodyFatScreen({super.key});

  @override
  State<BodyFatScreen> createState() => _BodyFatScreenState();
}

class _BodyFatScreenState extends State<BodyFatScreen> {
  // Gender selection (male / female)

  String gender = "male";

  // User input measurements

  double weight = 70;
  double height = 170;
  double neck = 40;
  double waist = 80;
  double hip = 90;

  // Calculation results

  double bodyFat = 0;
  double fatMass = 0;
  double leanMass = 0;
  String category = "";

  // ================= BODY FAT CALCULATION =================

  void calculateBodyFat() {
    // Validate input values
    if (weight <= 0 || height <= 0 || neck <= 0 || waist <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(AppStrings.get("invalid_values"))));
      return;
    }
    // Validate male formula constraints
    if (gender == "male" && waist <= neck) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(AppStrings.get("invalid_values"))));
      return;
    }

    // Validate female formula constraints
    if (gender == "female" && (waist + hip <= neck)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(AppStrings.get("invalid_values"))));
      return;
    }

    double bf = 0;

    if (gender == "male") {
      bf =
          86.010 * log(waist - neck) / ln10 -
          70.041 * log(height) / ln10 +
          36.76;
    } else {
      bf =
          163.205 * log(waist + hip - neck) / ln10 -
          97.684 * log(height) / ln10 -
          78.387;
    }

    // Fat mass calculation
    double fat = weight * (bf / 100);
    // Lean body mass calculation
    double lean = weight - fat;

    String cat = "";

    // ================= BODY FAT CATEGORY (MALE) =================
    if (gender == "male") {
      if (bf <= 5) {
        cat = "Essential Fat";
      } else if (bf <= 13) {
        cat = "Athlete";
      } else if (bf <= 17) {
        cat = "Fitness";
      } else if (bf <= 24) {
        cat = "Average";
      } else {
        cat = "Obese";
      }
    }
    // ================= BODY FAT CATEGORY (FEMALE) =================
    else {
      if (bf <= 13) {
        cat = "Essential Fat";
      } else if (bf <= 20) {
        cat = "Athlete";
      } else if (bf <= 24) {
        cat = "Fitness";
      } else if (bf <= 31) {
        cat = "Average";
      } else {
        cat = "Obese";
      }
    }

    // Update UI state with results
    setState(() {
      bodyFat = bf;
      fatMass = fat;
      leanMass = lean;
      category = cat;
    });
  }

  // ================= INPUT FIELD =================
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

  // ================= GENDER DROPDOWN =================
  Widget _dropdown() {
    return Row(
      children: [
        Text(AppStrings.get("gender")),
        const SizedBox(width: 15),
        Expanded(
          child: DropdownButton<String>(
            value: gender,
            isExpanded: true,
            items: [
              DropdownMenuItem(
                value: "male",
                child: Text(AppStrings.get("male")),
              ),
              DropdownMenuItem(
                value: "female",
                child: Text(AppStrings.get("female")),
              ),
            ],
            onChanged: (val) => setState(() => gender = val!),
          ),
        ),
      ],
    );
  }

  // ================= RESULT WIDGET =================
  Widget _result() {
    if (bodyFat == 0) return const SizedBox();

    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          // Body fat percentage result
          Text(
            "${AppStrings.get("body_fat")}: ${bodyFat.toStringAsFixed(1)} %",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          // Fat mass result
          Text(
            "${AppStrings.get("fat_mass")}: ${fatMass.toStringAsFixed(1)} kg",
          ),
          // Lean mass result
          Text(
            "${AppStrings.get("lean_mass")}: ${leanMass.toStringAsFixed(1)} kg",
          ),
          const SizedBox(height: 10),
          // Category result
          Text(
            "${AppStrings.get("category")}: $category",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // App bar with info button
      appBar: AppBar(
        title: Text(AppStrings.get("body_fat_calc")),
        backgroundColor: AppColors.primaryGreen,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            // Show explanation dialog
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(AppStrings.get("body_fat_info")),
                  content: Text(AppStrings.get("body_fat_info_dialog")),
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

      // Body input form
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _dropdown(),

          _input(
            AppStrings.get("weight"),
            (v) => weight = double.tryParse(v) ?? 0,
          ),
          _input(
            AppStrings.get("height"),
            (v) => height = double.tryParse(v) ?? 0,
          ),
          _input(AppStrings.get("neck"), (v) => neck = double.tryParse(v) ?? 0),
          _input(
            AppStrings.get("waist"),
            (v) => waist = double.tryParse(v) ?? 0,
          ),

          // Only show hip input for females
          if (gender == "female")
            _input(AppStrings.get("hip"), (v) => hip = double.tryParse(v) ?? 0),

          const SizedBox(height: 20),

          // Calculate button
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: calculateBodyFat,
            child: Text(AppStrings.get("calculate")),
          ),

          // Result section
          _result(),
        ],
      ),
    );
  }
}
