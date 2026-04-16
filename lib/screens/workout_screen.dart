import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/global_data.dart';
import '../models/workout_model.dart';
import '../services/storage_service.dart';
import '../lang/app_strings.dart';

// This screen allows the user to manage workouts (add, edit, delete) for each selected date.

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  // Load workouts from storage when the screen initializes

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  // Get the current selected date key in string format

  String get selectedKey {
    final d = GlobalData.selectedDate;
    return GlobalData.formatDate(d);
  }

  @override
  void initState() {
    super.initState();
    _loadWorkouts();
  }

  // Fetch workouts from local storage and update global state

  void _loadWorkouts() async {
    final data = await StorageService.loadWorkoutsMap();
    setState(() => GlobalData.workoutsByDate = data);
  }

  List<Workout> get workouts => GlobalData.workoutsByDate[selectedKey] ?? [];

  // ================= DATE PICKER =================
  // Widget for navigating and selecting dates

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

          // 🔥 نفس شكل باقي الصفحات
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
              "${GlobalData.selectedDate.year}-${GlobalData.selectedDate.month}-${GlobalData.selectedDate.day}",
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

  // ================= ADD =================
  // Show dialog to add a new workout

  void _addWorkout() async {
    String name = "";
    int sets = 0;
    int reps = 0;
    double weight = 0;
    String note = "";

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppStrings.get("add_workout")),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _field(AppStrings.get("exercise"), (v) => name = v),
              _field(
                AppStrings.get("sets"),
                (v) => sets = int.tryParse(v) ?? 0,
              ),
              _field(
                AppStrings.get("reps"),
                (v) => reps = int.tryParse(v) ?? 0,
              ),
              _field(
                AppStrings.get("weight"),
                (v) => weight = double.tryParse(v) ?? 0,
              ),
              _field(AppStrings.get("note"), (v) => note = v),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              List<Workout> list = GlobalData.workoutsByDate[selectedKey] ?? [];

              list.add(
                Workout(
                  name: name,
                  sets: sets,
                  reps: reps,
                  weight: weight,
                  note: note,
                ),
              );

              GlobalData.workoutsByDate[selectedKey] = list;

              await StorageService.saveWorkoutsMap(GlobalData.workoutsByDate);

              setState(() {});
              Navigator.pop(context);
            },
            child: Text(AppStrings.get("save")),
          ),
        ],
      ),
    );
  }

  // ================= EDIT =================
  // Show dialog to edit an existing workout

  void _editWorkout(Workout workout) async {
    TextEditingController name = TextEditingController(text: workout.name);
    TextEditingController sets = TextEditingController(
      text: workout.sets.toString(),
    );
    TextEditingController reps = TextEditingController(
      text: workout.reps.toString(),
    );
    TextEditingController weight = TextEditingController(
      text: workout.weight.toString(),
    );
    TextEditingController note = TextEditingController(text: workout.note);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppStrings.get("edit_workout")),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _fieldController(name, "Exercise"),
              _fieldController(sets, "Sets"),
              _fieldController(reps, "Reps"),
              _fieldController(weight, "Weight"),
              _fieldController(note, "Note"),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              List<Workout> list = GlobalData.workoutsByDate[selectedKey] ?? [];

              int index = list.indexWhere((w) => w.name == workout.name);

              list[index] = workout.copyWith(
                name: name.text,
                sets: int.tryParse(sets.text) ?? 0,
                reps: int.tryParse(reps.text) ?? 0,
                weight: double.tryParse(weight.text) ?? 0,
                note: note.text,
              );

              await StorageService.saveWorkoutsMap(GlobalData.workoutsByDate);

              setState(() {});
              Navigator.pop(context);
            },
            child: Text(AppStrings.get("save")),
          ),
        ],
      ),
    );
  }

  // ================= DELETE =================
  // Delete a workout and update storage

  void _deleteWorkout(Workout workout) async {
    List<Workout> list = GlobalData.workoutsByDate[selectedKey] ?? [];

    setState(() {
      list.remove(workout);
    });

    await StorageService.saveWorkoutsMap(GlobalData.workoutsByDate);
  }

  Widget _field(String label, Function(String) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        decoration: InputDecoration(labelText: label),
        onChanged: onChanged,
      ),
    );
  }

  Widget _fieldController(TextEditingController c, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: c,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  // ================= UI =================
  // Build the main UI of the workout screen

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get("workout")),
        backgroundColor: AppColors.primaryGreen,
      ),
      body: Column(
        children: [
          _datePicker(),

          Expanded(
            child: workouts.isEmpty
                ? Center(child: Text(AppStrings.get("no_workouts")))
                : ListView(
                    children: workouts.map((w) {
                      return ListTile(
                        title: Text(w.name),
                        subtitle: Text(
                          "${w.sets} ${AppStrings.get("sets")} × "
                          "${w.reps} ${AppStrings.get("reps")} | "
                          "${w.weight} ${AppStrings.get("kg")}"
                          "${w.note.isNotEmpty ? "\n${w.note}" : ""}",
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: AppColors.primaryGreen,
                              ),
                              onPressed: () => _editWorkout(w),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: AppColors.red,
                              ),
                              onPressed: () => _deleteWorkout(w),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryGreen,
        onPressed: _addWorkout,
        child: const Icon(Icons.add),
      ),
    );
  }
}
