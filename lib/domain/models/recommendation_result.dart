import 'exercise_definition.dart';

/// Outcome of the on-device ML recommendation workflow (SRDS FR-06 to FR-10).
enum RecommendationStatus {
  candidateAvailable,
  noResultInvalidInput,
  noResultUnsupportedInput,
  noResultLowConfidence,
  noResultRuntimeError,
}

/// RECOMMENDATION entity (SRDS Section 12.1, Appendix D).
class RecommendationResult {
  const RecommendationResult({
    required this.recordId,
    required this.profileId,
    required this.modelVersion,
    required this.schemaVersion,
    required this.status,
    required this.limitationsNotice,
    this.category,
    this.confidence,
    this.reason,
  });

  final String recordId;
  final String profileId;
  final String modelVersion;
  final String schemaVersion;
  final RecommendationStatus status;
  final String limitationsNotice;
  final ExerciseCategory? category;
  final double? confidence;
  final String? reason;

  bool get hasCandidate =>
      status == RecommendationStatus.candidateAvailable && category != null;
}
