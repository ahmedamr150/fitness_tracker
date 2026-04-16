import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/global_data.dart';
import '../services/storage_service.dart';
import '../lang/app_strings.dart';

// Home screen showing calories, macros, and daily progress

class HomeScreen extends StatefulWidget {
  final PageController pageController;

  const HomeScreen({super.key, required this.pageController});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double estimatedCalories = 0;

  // Load goals and meals on start

  @override
  void initState() {
    super.initState();
    _loadGoals();
    _loadMeals();
  }

  // Load daily meals from storage

  Future<void> _loadMeals() async {
    final data = await StorageService.loadDailyMealsMap();
    setState(() {
      GlobalData.dailyMealsByDate = data;
    });
  }

  // Load goals for current or closest previous date

  Future<void> _loadGoals() async {
    final allGoals = await StorageService.loadAllGoals();

    Map<String, dynamic>? goal;

    // لو في goal لليوم
    if (allGoals.containsKey(selectedKey) && allGoals[selectedKey].isNotEmpty) {
      goal = allGoals[selectedKey];
    } else {
      // 🔥 هات آخر goal قبل اليوم
      final keys = allGoals.keys.toList()..sort();

      for (int i = keys.length - 1; i >= 0; i--) {
        try {
          final date = DateTime.parse(keys[i]);

          if ((date.isBefore(GlobalData.selectedDate) ||
                  date.isAtSameMomentAs(GlobalData.selectedDate)) &&
              allGoals[keys[i]].isNotEmpty) {
            goal = allGoals[keys[i]];
            break;
          }
        } catch (e) {
          continue;
        }
      }
    }

    if (goal != null) {
      setState(() {
        GlobalData.tdee = (goal!['calories'] ?? 0).toDouble();
        GlobalData.proteinGoal = (goal['protein'] ?? 0).toDouble();
        GlobalData.carbsGoal = (goal['carbs'] ?? 0).toDouble();
        GlobalData.fatsGoal = (goal['fats'] ?? 0).toDouble();
        GlobalData.fiberGoal = (goal['fiber'] ?? 0).toDouble();
        GlobalData.isGoalSet = true;
      });
    } else {
      setState(() {
        GlobalData.isGoalSet = false;
      });
    }
  }

  String get selectedKey {
    return GlobalData.formatDate(GlobalData.selectedDate);
  }

  List get meals => GlobalData.dailyMealsByDate[selectedKey] ?? [];

  double totalCalories() => meals.fold(0.0, (sum, m) => sum + m.calories);
  double totalProtein() => meals.fold(0.0, (sum, m) => sum + m.protein);
  double totalCarbs() => meals.fold(0.0, (sum, m) => sum + m.carbs);
  double totalFats() => meals.fold(0.0, (sum, m) => sum + m.fats);
  double totalFiber() => meals.fold(0.0, (sum, m) => sum + m.fiber);

  // ================= DATE PICKER =================
  // Date navigation (previous / next / picker)

  Widget _datePicker() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () async {
              setState(() {
                GlobalData.selectedDate = GlobalData.selectedDate.subtract(
                  const Duration(days: 1),
                );
              });
              await _loadGoals();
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
                _loadGoals();
              }
            },
            child: Text(
              GlobalData.formatDate(GlobalData.selectedDate),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () async {
              setState(() {
                GlobalData.selectedDate = GlobalData.selectedDate.add(
                  const Duration(days: 1),
                );
              });
              await _loadGoals();
            },
          ),
        ],
      ),
    );
  }

  // ================= SET GOAL =================
  // Open dialog to set daily nutrition goals manually or using TDEE

  Future<void> openSetGoal() async {
    TextEditingController cal = TextEditingController();
    TextEditingController protein = TextEditingController();
    TextEditingController carbs = TextEditingController();
    TextEditingController fats = TextEditingController();
    TextEditingController fiber = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void updateCalc() {
              double p = double.tryParse(protein.text) ?? 0;
              double c = double.tryParse(carbs.text) ?? 0;
              double f = double.tryParse(fats.text) ?? 0;

              setModalState(() {
                estimatedCalories = (p * 4) + (c * 4) + (f * 9);
              });
            }

            return AlertDialog(
              title: Text(AppStrings.get("set_goal_title")),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    Text(
                      AppStrings.get("set_goal_hint"),
                      style: const TextStyle(color: AppColors.grey),
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                        ),
                        onPressed: () async {
                          Navigator.pop(context);
                          await Navigator.pushNamed(context, "/tdee");
                          await _loadGoals();
                          setState(() {});
                        },
                        child: Text(AppStrings.get("use_tdee")),
                      ),
                    ),

                    const SizedBox(height: 15),
                    const Divider(),

                    _field(cal, AppStrings.get("target_calories")),
                    _field(
                      protein,
                      AppStrings.get("protein"),
                      onChanged: (_) => updateCalc(),
                    ),
                    _field(
                      carbs,
                      AppStrings.get("carbs"),
                      onChanged: (_) => updateCalc(),
                    ),
                    _field(
                      fats,
                      AppStrings.get("fats"),
                      onChanged: (_) => updateCalc(),
                    ),
                    _field(fiber, AppStrings.get("fiber")),

                    const SizedBox(height: 10),

                    Text(
                      "${AppStrings.get("estimated_calories")}: "
                      "${estimatedCalories.toStringAsFixed(0)} cal 🔥",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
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
                    double cals =
                        double.tryParse(cal.text) ?? estimatedCalories;
                    double p = double.tryParse(protein.text) ?? 0;
                    double c = double.tryParse(carbs.text) ?? 0;
                    double f = double.tryParse(fats.text) ?? 0;
                    double fi = double.tryParse(fiber.text) ?? 0;

                    setState(() {
                      GlobalData.tdee = cals;
                      GlobalData.proteinGoal = p;
                      GlobalData.carbsGoal = c;
                      GlobalData.fatsGoal = f;
                      GlobalData.fiberGoal = fi;
                      GlobalData.isGoalSet = true;
                    });

                    await StorageService.saveGoalsByDate(selectedKey, {
                      "calories": cals,
                      "protein": p,
                      "carbs": c,
                      "fats": f,
                      "fiber": fi,
                      "startDate": selectedKey,
                    });

                    Navigator.pop(context, true);
                  },
                  child: Text(AppStrings.get("save")),
                ),
              ],
            );
          },
        );
      },
    );

    setState(() {});
  }

  // ================= RESET =================
  // Reset current goals

  void resetGoal() async {
    await StorageService.saveGoalsByDate(selectedKey, {});
    await _loadGoals();

    setState(() {
      GlobalData.isGoalSet = false;
      GlobalData.tdee = 0;
      GlobalData.proteinGoal = 0;
      GlobalData.carbsGoal = 0;
      GlobalData.fatsGoal = 0;
      GlobalData.fiberGoal = 0;
    });
  }

  Widget _field(
    TextEditingController c,
    String label, {
    Function(String)? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: c,
        keyboardType: TextInputType.number,
        onChanged: onChanged,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  // ================= UI =================
  // Main UI of home screen

  @override
  Widget build(BuildContext context) {
    double consumed = totalCalories();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get("home")),
        backgroundColor: AppColors.primaryGreen,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _datePicker(),
            const SizedBox(height: 10),

            // 🔥 الكارد الكبير
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.grey.shade200, blurRadius: 10),
                ],
              ),
              child: GlobalData.isGoalSet
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${consumed.toStringAsFixed(0)} / "
                          "${GlobalData.tdee.toStringAsFixed(0)} cal",
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 15),

                        LinearProgressIndicator(
                          value: GlobalData.tdee == 0
                              ? 0
                              : (consumed / GlobalData.tdee).clamp(0, 1),
                          minHeight: 12,
                          backgroundColor: AppColors.lightGreen,
                          color: AppColors.primaryGreen,
                        ),

                        const SizedBox(height: 20),

                        _macro(
                          AppStrings.get("protein"),
                          totalProtein(),
                          GlobalData.proteinGoal,
                          Colors.red,
                        ),
                        _macro(
                          AppStrings.get("carbs"),
                          totalCarbs(),
                          GlobalData.carbsGoal,
                          Colors.green,
                        ),
                        _macro(
                          AppStrings.get("fats"),
                          totalFats(),
                          GlobalData.fatsGoal,
                          Colors.orange,
                        ),
                        _macro(
                          AppStrings.get("fiber"),
                          totalFiber(),
                          GlobalData.fiberGoal,
                          Colors.purple,
                        ),

                        TextButton.icon(
                          onPressed: resetGoal,
                          icon: const Icon(Icons.refresh, color: Colors.red),
                          label: Text(
                            AppStrings.get("reset_goals"),
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        Text(
                          AppStrings.get("set_goal_hint"),
                          style: const TextStyle(color: AppColors.grey),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: openSetGoal,
                          child: Text(AppStrings.get("set_goal")),
                        ),
                      ],
                    ),
            ),

            const SizedBox(height: 20),

            // 🔥 SHORTCUTS GRID
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _shortcutCard(
                    AppStrings.get("food"),
                    Icons.restaurant,
                    () => _goToPage(1),
                  ),
                  _shortcutCard(
                    AppStrings.get("tdee"),
                    Icons.local_fire_department,
                    () => _goToPage(2),
                  ),
                  _shortcutCard(
                    AppStrings.get("body_fat"),
                    Icons.monitor_weight,
                    () => _goToPage(3),
                  ),
                  _shortcutCard(
                    AppStrings.get("workout"),
                    Icons.fitness_center,
                    () => _goToPage(4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _macro(String title, double value, double goal, Color color) {
    double progress = goal == 0 ? 0 : (value / goal).clamp(0, 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title),
            Text("${value.toStringAsFixed(0)} / ${goal.toStringAsFixed(0)} g"),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: progress,
          minHeight: 8,
          backgroundColor: Colors.grey.shade300,
          color: color,
        ),
      ],
    );
  }

  void _goToPage(int index) {
    widget.pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Widget _shortcutCard(String title, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 10)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: AppColors.primaryGreen),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
