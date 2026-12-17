import '../../core/localization/app_language.dart';

/// Post-exercise patient feedback options (Upgrade #4 & #5).
enum PostExerciseFeedback {
  feltGood('Felt Good', 'بہتر محسوس ہوا'),
  slightDiscomfort('Slight Discomfort', 'ہلکی تکلیف'),
  painful('Painful', 'درد ہوا');

  const PostExerciseFeedback(this.labelEn, this.labelUr);

  final String labelEn;
  final String labelUr;

  String label(AppLanguage lang) => lang == AppLanguage.urdu ? labelUr : labelEn;

  static PostExerciseFeedback fromStored(String? value) {
    for (final fb in values) {
      if (fb.name == value || fb.labelEn == value) return fb;
    }
    return PostExerciseFeedback.feltGood;
  }
}

/// Completed or paused exercise session record mapped to SQLite `exercise_sessions`.
class ExerciseCompletionRecord {
  const ExerciseCompletionRecord({
    required this.completionId,
    required this.exerciseId,
    required this.completedAt,
    required this.prePainScore,
    required this.postPainScore,
    required this.feedback,
    this.status = 'completed',
    this.exerciseName,
    this.painLevel,
  });

  final String completionId;
  final String exerciseId;
  final DateTime completedAt;
  final int prePainScore;
  final int postPainScore;
  final PostExerciseFeedback feedback;
  final String status; // 'completed' or 'paused'
  final String? exerciseName;
  final String? painLevel;

  Map<String, dynamic> toJson() => {
        'completionId': completionId,
        'exerciseId': exerciseId,
        'completedAt': completedAt.toIso8601String(),
        'prePainScore': prePainScore,
        'postPainScore': postPainScore,
        'feedback': feedback.labelEn,
        'status': status,
        'exerciseName': exerciseName,
        'painLevel': painLevel,
      };

  factory ExerciseCompletionRecord.fromJson(Map<String, dynamic> json) {
    return ExerciseCompletionRecord(
      completionId: json['completionId'] as String,
      exerciseId: json['exerciseId'] as String,
      completedAt: DateTime.parse(json['completedAt'] as String),
      prePainScore: (json['prePainScore'] as int?) ?? 5,
      postPainScore: (json['postPainScore'] as int?) ?? 5,
      feedback: PostExerciseFeedback.fromStored(json['feedback'] as String?),
      status: (json['status'] as String?) ?? 'completed',
      exerciseName: json['exerciseName'] as String?,
      painLevel: json['painLevel'] as String?,
    );
  }
}

/// A saved pain report & recommended exercises mapped to SQLite `intake_records`.
class PainConsultationRecord {
  const PainConsultationRecord({
    required this.recordId,
    required this.createdAt,
    required this.languageCode,
    required this.reportedText,
    required this.detectedConditionEn,
    required this.detectedConditionUr,
    required this.painAreaKey,
    required this.painSeverity,
    required this.recommendedExerciseIds,
    this.painSeverityLabel,
    this.recommendedCategory,
  });

  final String recordId;
  final DateTime createdAt;
  final String languageCode;
  final String reportedText;
  final String detectedConditionEn;
  final String detectedConditionUr;
  final String painAreaKey;
  final int painSeverity;
  final List<String> recommendedExerciseIds;
  final String? painSeverityLabel;
  final String? recommendedCategory;

  String conditionLabel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? detectedConditionUr : detectedConditionEn;

  Map<String, dynamic> toJson() => {
        'recordId': recordId,
        'createdAt': createdAt.toIso8601String(),
        'languageCode': languageCode,
        'reportedText': reportedText,
        'detectedConditionEn': detectedConditionEn,
        'detectedConditionUr': detectedConditionUr,
        'painAreaKey': painAreaKey,
        'painSeverity': painSeverity,
        'recommendedExerciseIds': recommendedExerciseIds,
        'painSeverityLabel': painSeverityLabel,
        'recommendedCategory': recommendedCategory,
      };

  factory PainConsultationRecord.fromJson(Map<String, dynamic> json) {
    return PainConsultationRecord(
      recordId: json['recordId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      languageCode: (json['languageCode'] as String?) ?? 'en',
      reportedText: (json['reportedText'] as String?) ?? '',
      detectedConditionEn: (json['detectedConditionEn'] as String?) ?? '',
      detectedConditionUr: (json['detectedConditionUr'] as String?) ?? '',
      painAreaKey: (json['painAreaKey'] as String?) ?? 'general',
      painSeverity: (json['painSeverity'] as int?) ?? 5,
      recommendedExerciseIds:
          (json['recommendedExerciseIds'] as List<dynamic>? ?? const [])
              .cast<String>(),
      painSeverityLabel: json['painSeverityLabel'] as String?,
      recommendedCategory: json['recommendedCategory'] as String?,
    );
  }
}

/// Patient account aggregate assembled from SQLite tables (`users`, `patients`,
/// `consents`, `intake_records`, and `exercise_sessions`).
class PatientAccount {
  const PatientAccount({
    required this.userId,
    required this.email,
    required this.passwordHash,
    required this.createdAt,
    this.profileId,
    this.fullName,
    this.age,
    this.weightKg,
    this.gender,
    this.preferredLanguage = AppLanguage.english,
    this.medicalNotes,
    this.facialConsentGranted = false,
    this.audioSpeedPreference = 0.75,
    this.history = const [],
    this.completions = const [],
  });

  final String userId;
  final String email;
  final String passwordHash;
  final DateTime createdAt;

  final String? profileId;
  final String? fullName;
  final int? age;
  final double? weightKg;
  final String? gender;
  final AppLanguage preferredLanguage;
  final String? medicalNotes;
  final bool facialConsentGranted;
  final double audioSpeedPreference;
  final List<PainConsultationRecord> history;
  final List<ExerciseCompletionRecord> completions;

  bool get isProfileComplete =>
      profileId != null &&
      fullName != null &&
      fullName!.trim().isNotEmpty &&
      age != null &&
      gender != null &&
      gender!.trim().isNotEmpty;

  /// Unique exercise IDs completed on the current calendar day.
  Set<String> completedExerciseIdsToday([DateTime? now]) {
    final ref = now ?? DateTime.now();
    return completions
        .where((c) =>
            c.status == 'completed' &&
            c.completedAt.year == ref.year &&
            c.completedAt.month == ref.month &&
            c.completedAt.day == ref.day)
        .map((c) => c.exerciseId)
        .toSet();
  }

  bool isCompletedToday(String exerciseId, [DateTime? now]) =>
      completedExerciseIdsToday(now).contains(exerciseId);

  PatientAccount copyWith({
    String? profileId,
    String? fullName,
    int? age,
    double? weightKg,
    String? gender,
    AppLanguage? preferredLanguage,
    String? medicalNotes,
    bool? facialConsentGranted,
    double? audioSpeedPreference,
    List<PainConsultationRecord>? history,
    List<ExerciseCompletionRecord>? completions,
  }) {
    return PatientAccount(
      userId: userId,
      email: email,
      passwordHash: passwordHash,
      createdAt: createdAt,
      profileId: profileId ?? this.profileId,
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      weightKg: weightKg ?? this.weightKg,
      gender: gender ?? this.gender,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      medicalNotes: medicalNotes ?? this.medicalNotes,
      facialConsentGranted: facialConsentGranted ?? this.facialConsentGranted,
      audioSpeedPreference: audioSpeedPreference ?? this.audioSpeedPreference,
      history: history ?? this.history,
      completions: completions ?? this.completions,
    );
  }
}
