import '../../core/localization/app_language.dart';

/// Pain severity tiers used to tailor physiotherapy exercise intensity.
/// - Mild (1–3): Active strengthening & stability
/// - Moderate (4–6): Controlled sub-acute / active-assisted mobility
/// - Severe (7–10): Gentle, low-impact acute/passive relief
enum PainSeverityTier {
  mild(
    'Mild (1–3)',
    'ہلکا درد (1–3)',
    'Strengthening & Active ROM',
    'مضبوطی اور مکمل حرکت',
    2,
  ),
  moderate(
    'Moderate (4–6)',
    'درمیانہ درد (4–6)',
    'Sub-Acute / Assisted Mobility',
    'درمیانی اور معاون حرکت',
    5,
  ),
  severe(
    'Severe (7–10)',
    'شدید درد (7–10)',
    'Acute / Passive Relief',
    'شدید درد میں نرم آرام',
    8,
  );

  const PainSeverityTier(
    this.labelEn,
    this.labelUr,
    this.categoryEn,
    this.categoryUr,
    this.defaultScore,
  );

  final String labelEn;
  final String labelUr;
  final String categoryEn;
  final String categoryUr;
  final int defaultScore;

  String label(AppLanguage lang) => lang == AppLanguage.urdu ? labelUr : labelEn;
  String category(AppLanguage lang) =>
      lang == AppLanguage.urdu ? categoryUr : categoryEn;

  static PainSeverityTier fromScore(int severity) {
    if (severity >= 7) return PainSeverityTier.severe;
    if (severity >= 4) return PainSeverityTier.moderate;
    return PainSeverityTier.mild;
  }
}

/// Animation posture/movement template rendered by [ExerciseDemoAnimator].
enum ExerciseAnimationType {
  catCow,
  kneeToChest,
  pelvicTilt,
  chinTuck,
  neckSideTilt,
  shoulderAbduction,
  pendulumSwing,
  wallWalk,
  seatedHeelSlide,
  straightLegRaise,
  miniSquat,
  wristStretch,
  anklePump,
}

/// A single step in an exercise with synchronized English & Urdu guidance.
class ExerciseStepGuide {
  const ExerciseStepGuide({
    required this.stepNumber,
    required this.titleEn,
    required this.titleUr,
    required this.instructionEn,
    required this.instructionUr,
  });

  final int stepNumber;
  final String titleEn;
  final String titleUr;
  final String instructionEn;
  final String instructionUr;

  String title(AppLanguage lang) => lang == AppLanguage.urdu ? titleUr : titleEn;
  String instruction(AppLanguage lang) =>
      lang == AppLanguage.urdu ? instructionUr : instructionEn;
}

/// Complete bilingual physiotherapy exercise entry with severity tier,
/// animation template, guided hold/rest timer, and audio steps.
class GuidedExercise {
  const GuidedExercise({
    required this.id,
    required this.painAreaKey,
    required this.targetSeverityTier,
    required this.nameEn,
    required this.nameUr,
    required this.targetAreaEn,
    required this.targetAreaUr,
    required this.summaryEn,
    required this.summaryUr,
    required this.repsGuidanceEn,
    required this.repsGuidanceUr,
    required this.safetyTipEn,
    required this.safetyTipUr,
    required this.animationType,
    required this.steps,
    this.holdSeconds = 10,
    this.restSeconds = 15,
  });

  final String id;
  final String painAreaKey;
  final PainSeverityTier targetSeverityTier;
  final String nameEn;
  final String nameUr;
  final String targetAreaEn;
  final String targetAreaUr;
  final String summaryEn;
  final String summaryUr;
  final String repsGuidanceEn;
  final String repsGuidanceUr;
  final String safetyTipEn;
  final String safetyTipUr;
  final ExerciseAnimationType animationType;
  final List<ExerciseStepGuide> steps;
  final int holdSeconds;
  final int restSeconds;

  String name(AppLanguage lang) => lang == AppLanguage.urdu ? nameUr : nameEn;
  String targetArea(AppLanguage lang) =>
      lang == AppLanguage.urdu ? targetAreaUr : targetAreaEn;
  String summary(AppLanguage lang) =>
      lang == AppLanguage.urdu ? summaryUr : summaryEn;
  String repsGuidance(AppLanguage lang) =>
      lang == AppLanguage.urdu ? repsGuidanceUr : repsGuidanceEn;
  String safetyTip(AppLanguage lang) =>
      lang == AppLanguage.urdu ? safetyTipUr : safetyTipEn;
}
