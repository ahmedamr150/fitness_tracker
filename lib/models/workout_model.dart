class Workout {
  // Workout basic information
  final String name; // Exercise name
  final int sets; // Number of sets
  final int reps; // Number of repetitions per set
  final double weight; // Weight used in the workout
  final String note; // Optional note for the workout

  Workout({
    required this.name,
    required this.sets,
    required this.reps,
    required this.weight,
    this.note = "",
  });

  // ================= COPY WITH =================
  // Creates a new Workout object with updated values while keeping old ones
  Workout copyWith({
    String? name,
    int? sets,
    int? reps,
    double? weight,
    String? note,
  }) {
    return Workout(
      name: name ?? this.name,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      weight: weight ?? this.weight,
      note: note ?? this.note,
    );
  }

  // ================= TO JSON =================
  // Converts Workout object into a JSON map for storage or API usage
  Map<String, dynamic> toJson() => {
    'name': name,
    'sets': sets,
    'reps': reps,
    'weight': weight,
    'note': note,
  };

  // ================= FROM JSON =================
  // Creates a Workout object from JSON map (used when loading data)
  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      name: json['name'] ?? "", // Default empty string if null
      sets: json['sets'] ?? 0, // Default 0 if null
      reps: json['reps'] ?? 0, // Default 0 if null
      weight: (json['weight'] as num?)?.toDouble() ?? 0, // Safe conversion
      note: json['note'] ?? "", // Default empty note
    );
  }
}
