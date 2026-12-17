/// Broad candidate exercise categories (SRDS Section 5.1).
enum ExerciseCategory {
  acutePassiveMobility('Acute / Passive Mobility'),
  subAcuteActiveAssisted('Sub-Acute / Active-Assisted'),
  strengtheningActiveRange('Strengthening / Active Range');

  const ExerciseCategory(this.label);

  final String label;
}

/// EXERCISE entity with versioned ROM corridors (SRDS Section 12.1, 16.4).
class ExerciseDefinition {
  const ExerciseDefinition({
    required this.exerciseId,
    required this.name,
    required this.category,
    required this.instructions,
    required this.landmarkTriplet,
    required this.rulesVersion,
    required this.romMinDeg,
    required this.romMaxDeg,
    required this.clinicallyReviewed,
  });

  final String exerciseId;
  final String name;
  final ExerciseCategory category;
  final String instructions;
  final List<String> landmarkTriplet; // [A, B (vertex), C]
  final String rulesVersion;
  final double romMinDeg;
  final double romMaxDeg;
  final bool clinicallyReviewed;
}
