import 'meal_model.dart';
import 'workout_model.dart';

/// GlobalData acts as a simple in-memory state manager for the app.
/// It holds shared data that can be accessed from anywhere in the app.
class GlobalData {
  /// Formats a DateTime object into a consistent string format (YYYY-MM-DD)
  /// This is used as a key for storing daily meals and workouts.
  static String formatDate(DateTime d) {
    return "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
  }

  /// Main meal library (all available meals in the system)
  static List<Meal> mealLibrary = [];

  // ================= CALENDAR SYSTEM =================

  /// Stores meals grouped by date (key = formatted date string)
  /// Example: "2026-04-11" -> List of meals eaten that day
  static Map<String, List<Meal>> dailyMealsByDate = {};

  /// Currently selected date in the calendar UI
  static DateTime selectedDate = DateTime.now();

  /// Stores workouts grouped by date (key = formatted date string)
  /// Example: "2026-04-11" -> List of workouts done that day
  static Map<String, List<Workout>> workoutsByDate = {};

  // ================= TDEE & GOALS =================

  /// Total Daily Energy Expenditure (calculated calories needed per day)
  static double tdee = 0;

  /// User nutrition goals (daily targets)
  static double proteinGoal = 0;
  static double carbsGoal = 0;
  static double fatsGoal = 0;
  static double fiberGoal = 0;

  /// Flag to check if user has already set their goals
  static bool isGoalSet = false;
}
