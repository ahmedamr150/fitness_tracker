import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal_model.dart';
import '../models/workout_model.dart';

// Storage Service
// Handles saving and loading all app data using SharedPreferences
// (Users - Meals - Goals - Workouts)

class StorageService {
  // Storage keys used in SharedPreferences

  static const String mealsKey = "meals";
  static const String dailyMealsKey = "dailyMeals";
  static const String goalsKey = "goals";
  static const String workoutsKey = "workoutsByDate";

  // NEW
  static const String usersKey = "users";
  static const String currentUserKey = "currentUser";

  static const int storageVersion = 2;

  // Get current user ID (email)
  // Used to separate each user's data

  static Future<String> _getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(currentUserKey);

    if (raw != null) {
      final user = jsonDecode(raw);
      return user["email"] ?? "guest";
    }

    return "guest";
  }

  // ================= SAFE READ =================

  // Safe read from SharedPreferences
  // Prevents crashes if data is corrupted

  static dynamic _safeRead(SharedPreferences prefs, String key) {
    try {
      return prefs.get(key);
    } catch (e) {
      return null;
    }
  }

  // ================= USERS =================

  // load all users
  static Future<List<Map<String, String>>> loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(usersKey);

    if (raw != null) {
      List decoded = jsonDecode(raw);
      return decoded.map((e) => Map<String, String>.from(e)).toList();
    }
    return [];
  }

  // save users list
  static Future<void> saveUsers(List<Map<String, String>> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(usersKey, jsonEncode(users));
  }

  // save current user session
  static Future<void> saveCurrentUser(Map<String, String> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(currentUserKey, jsonEncode(user));
  }

  // load current logged-in user
  static Future<Map<String, String>?> loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(currentUserKey);

    if (raw != null) {
      return Map<String, String>.from(jsonDecode(raw));
    }
    return null;
  }

  // Logout current user
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(currentUserKey);
  }

  // Delete user account and all related data
  static Future<void> deleteAccount(String email) async {
    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getString(usersKey);

    if (raw != null) {
      List decoded = jsonDecode(raw);

      decoded.removeWhere((u) => u["email"] == email);

      await prefs.setString(usersKey, jsonEncode(decoded));
    }

    // امسح كل داتا اليوزر
    await prefs.remove("${dailyMealsKey}_$email");
    await prefs.remove("${goalsKey}_$email");
    await prefs.remove("${workoutsKey}_$email");
    await prefs.remove("${mealsKey}_$email");

    // logout
    await prefs.remove(currentUserKey);
  }

  // ================= MEAL LIBRARY =================

  // Save meal library

  static Future<void> saveMeals(List<Meal> meals) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = meals.map((m) => jsonEncode(m.toJson())).toList();

    final userId = await _getUserId();

    await prefs.setStringList("${mealsKey}_$userId", jsonList);
  }

  // Load meal library

  static Future<List<Meal>> loadMeals() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await _getUserId();
    final raw = _safeRead(prefs, "${mealsKey}_$userId");
    if (raw is List<String>) {
      return raw.map((j) => Meal.fromJson(jsonDecode(j))).toList();
    }

    return [];
  }

  // ================= DAILY MEALS =================

  // Save daily meals per date for each user

  static Future<void> saveDailyMealsMap(Map<String, List<Meal>> data) async {
    final prefs = await SharedPreferences.getInstance();

    Map<String, List<String>> encoded = {};

    data.forEach((key, value) {
      encoded[key] = value.map((m) => jsonEncode(m.toJson())).toList();
    });

    final userId = await _getUserId();
    await prefs.setString("${dailyMealsKey}_$userId", jsonEncode(encoded));
  }

  // Load daily meals data

  static Future<Map<String, List<Meal>>> loadDailyMealsMap() async {
    final prefs = await SharedPreferences.getInstance();

    final userId = await _getUserId();
    final raw = prefs.getString("${dailyMealsKey}_$userId");

    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;

        return decoded.map((key, value) {
          final list = (value as List)
              .map((e) => Meal.fromJson(jsonDecode(e)))
              .toList();
          return MapEntry(key, list);
        });
      } catch (_) {}
    }

    return {};
  }

  // ================= GOALS =================
  // Save goal for a specific date

  static Future<void> saveGoalsByDate(String date, Map data) async {
    final prefs = await SharedPreferences.getInstance();

    final allGoals = await loadAllGoals();
    allGoals[date] = data;

    final userId = await _getUserId();
    await prefs.setString("${goalsKey}_$userId", jsonEncode(allGoals));
  }

  // Load all saved goals

  static Future<Map<String, dynamic>> loadAllGoals() async {
    final prefs = await SharedPreferences.getInstance();

    final userId = await _getUserId();
    final raw = prefs.getString("${goalsKey}_$userId");

    if (raw != null) {
      return jsonDecode(raw);
    }

    return {};
  }

  // Load goals (raw data)

  static Future<Map<String, dynamic>?> loadGoals() async {
    final prefs = await SharedPreferences.getInstance();

    final userId = await _getUserId();
    final raw = prefs.getString("${goalsKey}_$userId");

    if (raw != null) {
      return jsonDecode(raw);
    }

    return null;
  }

  // Get closest goal before or equal to selected date

  static Future<Map<String, dynamic>?> getGoalForDate(String date) async {
    final allGoals = await loadAllGoals();

    if (allGoals.isEmpty) return null;

    DateTime target = DateTime.parse(date);

    String? closestDate;

    for (var key in allGoals.keys) {
      try {
        DateTime d = DateTime.parse(_fixDateFormat(key));

        if (d.isBefore(target) || d.isAtSameMomentAs(target)) {
          if (closestDate == null ||
              DateTime.parse(_fixDateFormat(closestDate)).isBefore(d)) {
            closestDate = key;
          }
        }
      } catch (_) {
        continue; // تجاهل أي داتا بايظة
      }
    }

    if (closestDate != null) {
      return allGoals[closestDate];
    }

    return null;
  }

  // Fix date format if malformed

  static String _fixDateFormat(String date) {
    try {
      final parts = date.split("-");
      if (parts.length != 3) return date;

      final year = parts[0];
      final month = parts[1].padLeft(2, '0');
      final day = parts[2].padLeft(2, '0');

      return "$year-$month-$day";
    } catch (_) {
      return date;
    }
  }

  // ================= WORKOUTS =================
  // Save workouts per date

  static Future<void> saveWorkoutsMap(Map<String, List<Workout>> data) async {
    final prefs = await SharedPreferences.getInstance();

    Map<String, List<String>> encoded = {};

    data.forEach((key, value) {
      encoded[key] = value.map((w) => jsonEncode(w.toJson())).toList();
    });

    final userId = await _getUserId();
    await prefs.setString("${workoutsKey}_$userId", jsonEncode(encoded));
  }

  // Load workouts data

  static Future<Map<String, List<Workout>>> loadWorkoutsMap() async {
    final prefs = await SharedPreferences.getInstance();

    final userId = await _getUserId();
    final raw = prefs.getString("${workoutsKey}_$userId");

    if (raw != null) {
      try {
        final decoded = jsonDecode(raw);

        if (decoded is Map<String, dynamic>) {
          return decoded.map((key, value) {
            final list = (value as List)
                .map((e) => Workout.fromJson(jsonDecode(e)))
                .toList();
            return MapEntry(key, list);
          });
        }
      } catch (e) {
        print("Workout decode error: $e");
      }
    }

    return {};
  }

  // ================= INIT =================
  // Initialize storage (version control)

  static Future<void> initStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("version", storageVersion);
  }
}
