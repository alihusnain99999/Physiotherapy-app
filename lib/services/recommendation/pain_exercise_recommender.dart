import '../../core/localization/app_language.dart';
import '../../domain/models/guided_exercise.dart';

class PainAreaOption {
  const PainAreaOption({
    required this.key,
    required this.labelEn,
    required this.labelUr,
    required this.conditionEn,
    required this.conditionUr,
  });

  final String key;
  final String labelEn;
  final String labelUr;
  final String conditionEn;
  final String conditionUr;

  String label(AppLanguage lang) => lang == AppLanguage.urdu ? labelUr : labelEn;
}

class PainAnalysisResult {
  const PainAnalysisResult({
    required this.matched,
    required this.painAreaKey,
    required this.severityTier,
    required this.conditionEn,
    required this.conditionUr,
    required this.exercises,
    required this.severeWarning,
  });

  final bool matched;
  final String painAreaKey;
  final PainSeverityTier severityTier;
  final String conditionEn;
  final String conditionUr;
  final List<GuidedExercise> exercises;
  final bool severeWarning;

  String condition(AppLanguage lang) =>
      lang == AppLanguage.urdu ? conditionUr : conditionEn;
}

/// Bilingual (English, Urdu, Roman Urdu) pain analyzer with STRICTLY DISTINCT
/// exercise sets for Severe (7–10), Moderate (4–6), and Mild (1–3) pain across
/// every body area (Bug #2 Fix).
class PainExerciseRecommender {
  const PainExerciseRecommender._();

  static const List<PainAreaOption> painAreas = [
    PainAreaOption(
      key: 'neck',
      labelEn: 'Neck',
      labelUr: 'گردن',
      conditionEn: 'Neck Stiffness & Pain',
      conditionUr: 'گردن کا درد اور اکڑاؤ',
    ),
    PainAreaOption(
      key: 'shoulder',
      labelEn: 'Shoulder',
      labelUr: 'کندھا',
      conditionEn: 'Shoulder Mobility Pain',
      conditionUr: 'کندھے کا درد',
    ),
    PainAreaOption(
      key: 'back',
      labelEn: 'Lower Back',
      labelUr: 'کمر',
      conditionEn: 'Lower Back Pain',
      conditionUr: 'کمر کا درد',
    ),
    PainAreaOption(
      key: 'wrist',
      labelEn: 'Wrist / Arm',
      labelUr: 'کلائی / بازو',
      conditionEn: 'Wrist & Forearm Strain',
      conditionUr: 'کلائی اور بازو کا درد',
    ),
    PainAreaOption(
      key: 'knee',
      labelEn: 'Knee',
      labelUr: 'گھٹنا',
      conditionEn: 'Knee Joint Pain',
      conditionUr: 'گھٹنے کا درد',
    ),
    PainAreaOption(
      key: 'ankle',
      labelEn: 'Ankle / Foot',
      labelUr: 'ٹخنہ / پاؤں',
      conditionEn: 'Ankle & Foot Stiffness',
      conditionUr: 'ٹخنے اور پاؤں کا درد',
    ),
  ];

  static const Map<String, List<String>> _keywordsByArea = {
    'back': [
      'back', 'lower back', 'spine', 'lumbar', 'waist', 'sciatica', 'hip',
      'کمر', 'ریڑھ', 'پیٹھ', 'کولہے', 'kamar', 'peeth', 'backache',
    ],
    'neck': [
      'neck', 'cervical', 'stiff neck', 'upper trapezius', 'headache',
      'گردن', 'گدی', 'gardan', 'gardi',
    ],
    'shoulder': [
      'shoulder', 'rotator', 'frozen shoulder', 'deltoid', 'collarbone',
      'کندھے', 'کندھا', 'کندھوں', 'kandha', 'kandhe', 'kandhon',
    ],
    'knee': [
      'knee', 'kneecap', 'patella', 'leg', 'thigh', 'quad',
      'گھٹنے', 'گھٹنا', 'گھٹنوں', 'ٹانگ', 'ghutna', 'ghutne', 'tang',
    ],
    'wrist': [
      'wrist', 'hand', 'elbow', 'forearm', 'carpal', 'arm', 'finger',
      'کلائی', 'ہاتھ', 'کہنی', 'بازو', 'kalai', 'hath', 'kohni', 'bazu',
    ],
    'ankle': [
      'ankle', 'foot', 'heel', 'calf', 'achilles', 'sprain', 'toe',
      'ٹخنہ', 'ٹخنے', 'پاؤں', 'ایڑی', 'پنڈلی', 'takhna', 'paon', 'erhi',
    ],
  };

  static const List<GuidedExercise> catalog = [
    // ==================== LOWER BACK ====================
    // SEVERE (7-10)
    GuidedExercise(
      id: 'ex_back_breathing',
      painAreaKey: 'back',
      targetSeverityTier: PainSeverityTier.severe,
      nameEn: 'Diaphragmatic Rest Breathing',
      nameUr: 'کمر کے آرام کے لیے گہرے سانس کی ورزش',
      targetAreaEn: 'Lower Back (Acute Pain Relief)',
      targetAreaUr: 'نچلی کمر (شدید درد میں آرام)',
      summaryEn:
          'Calms muscle guarding and acute lumbar spasm through slow belly breathing while supported.',
      summaryUr:
          'شدید کمر درد میں پٹھوں کے کھنچاؤ کو کم کرنے کے لیے آرام دہ گہرے سانس کی مشق۔',
      repsGuidanceEn: '5–6 slow breaths • Hold 5s • Rest 15s',
      repsGuidanceUr: '5 سے 6 گہرے سانس • 5 سیکنڈ روکیں • 15 سیکنڈ آرام',
      safetyTipEn:
          'Stop immediately if pain worsens and consult a physiotherapist.',
      safetyTipUr:
          'اگر درد بڑھے تو فوراً رک جائیں اور فزیو تھراپسٹ سے مشورہ کریں۔',
      animationType: ExerciseAnimationType.pelvicTilt,
      holdSeconds: 5,
      restSeconds: 15,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Lie Supported on Back',
          titleUr: 'کمر کے بل آرام سے لیٹیں',
          instructionEn:
              'Lie flat on your back with knees bent and a small pillow under your knees if comfortable.',
          instructionUr:
              'کمر کے بل آرام سے لیٹ جائیں، گھٹنے موڑ لیں اور آرام کے لیے گھٹنوں کے نیچے ہلکا تکیہ رکھ سکتے ہیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Inhale Gently Into Belly',
          titleUr: 'آہستہ گہرا سانس اندر لیں',
          instructionEn:
              'Place one hand on your belly and inhale slowly through your nose so your belly rises softly.',
          instructionUr:
              'ایک ہاتھ پیٹ پر رکھیں اور ناک سے آہستہ گہرا سانس لیں تاکہ پیٹ نرمی سے اوپر اٹھے۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Pause & Soften Lower Back',
          titleUr: 'کمر کو ڈھیلا چھوڑیں',
          instructionEn:
              'Hold calmly while letting your lower back muscles soften against the mat.',
          instructionUr:
              'کمر کے پٹھوں کو بالکل ڈھیلا چھوڑتے ہوئے چند سیکنڈ پرسکون رکیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Long Slow Exhale & Rest',
          titleUr: 'آہستہ سانس باہر نکالیں اور آرام کریں',
          instructionEn:
              'Exhale slowly through your mouth and rest completely before the next breath.',
          instructionUr:
              'منہ سے آہستہ سانس باہر نکالیں اور اگلے سانس سے پہلے مکمل آرام کریں۔',
        ),
      ],
    ),
    GuidedExercise(
      id: 'ex_pelvic_tilt',
      painAreaKey: 'back',
      targetSeverityTier: PainSeverityTier.severe,
      nameEn: 'Gentle Supine Pelvic Tilt',
      nameUr: 'لیٹ کر کمر کو نرم جھکاؤ دینے کی ورزش',
      targetAreaEn: 'Lower Back (Acute Gentle Mobility)',
      targetAreaUr: 'نچلی کمر (شدید درد میں نرم حرکت)',
      summaryEn:
          'Very gentle, low-impact pelvic rocking while lying down to ease acute lower back stiffness.',
      summaryUr:
          'شدید کمر درد میں لیٹ کر نچلی کمر کا تناؤ کم کرنے کی نہایت نرم ورزش۔',
      repsGuidanceEn: '5–8 gentle tilts • Hold 5s • Rest 15s',
      repsGuidanceUr: '5 سے 8 نرم بار • 5 سیکنڈ روکیں • 15 سیکنڈ آرام',
      safetyTipEn:
          'Stop immediately if pain worsens or radiates down your leg and consult a physiotherapist.',
      safetyTipUr:
          'اگر درد بڑھے یا ٹانگ میں جائے تو فوراً رک جائیں اور فزیو تھراپسٹ سے مشورہ کریں۔',
      animationType: ExerciseAnimationType.pelvicTilt,
      holdSeconds: 5,
      restSeconds: 15,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Rest Flat on Your Back',
          titleUr: 'کمر کے بل آرام سے لیٹیں',
          instructionEn:
              'Lie on your back with both knees bent and feet resting flat and relaxed.',
          instructionUr:
              'کمر کے بل آرام سے لیٹ جائیں، دونوں گھٹنے موڑیں اور پاؤں زمین پر سیدھے رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Gently Flatten Lower Back',
          titleUr: 'نچلی کمر کو ہلکا سا زمین سے لگائیں',
          instructionEn:
              'Exhale softly and gently flatten the small of your back toward the mat without straining.',
          instructionUr:
              'آہستہ سانس باہر نکالیں اور بغیر زور لگائے نچلی کمر کو ہلکا سا میٹ کی طرف دبائیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Hold Calmly & Breathe',
          titleUr: 'پرسکون روکیں اور سانس لیں',
          instructionEn:
              'Hold this gentle position while keeping your shoulders and jaw relaxed.',
          instructionUr:
              'کندھوں کو ڈھیلا رکھتے ہوئے اس نرم حالت میں رکیں اور آرام سے سانس لیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Release & Rest',
          titleUr: 'چھوڑ دیں اور آرام کریں',
          instructionEn:
              'Slowly relax back to neutral and rest before the next repetition.',
          instructionUr:
              'آہستہ سے کمر کو ڈھیلا چھوڑ دیں اور اگلی بار سے پہلے آرام کریں۔',
        ),
      ],
    ),
    // MODERATE (4-6)
    GuidedExercise(
      id: 'ex_cat_cow',
      painAreaKey: 'back',
      targetSeverityTier: PainSeverityTier.moderate,
      nameEn: 'Cat-Cow Spinal Stretch',
      nameUr: 'کیٹ کاؤ کمر کی ورزش',
      targetAreaEn: 'Lower & Mid Back',
      targetAreaUr: 'کمر اور ریڑھ کی ہڈی',
      summaryEn:
          'Controlled rhythmic arching and rounding of the spine to ease moderate lower back stiffness.',
      summaryUr:
          'درمیانے کمر درد اور اکڑاؤ کو کم کرنے کے لیے ریڑھ کی ہڈی کی منظم ورزش۔',
      repsGuidanceEn: '8–10 slow reps • 2 sets • Hold 8s',
      repsGuidanceUr: '8 سے 10 آہستہ بار • 2 سیٹ • 8 سیکنڈ روکیں',
      safetyTipEn:
          'Stop immediately if pain worsens and consult a physiotherapist.',
      safetyTipUr:
          'اگر درد بڑھے تو فوراً رک جائیں اور فزیو تھراپسٹ سے مشورہ کریں۔',
      animationType: ExerciseAnimationType.catCow,
      holdSeconds: 8,
      restSeconds: 12,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Tabletop Position',
          titleUr: 'ابتدائی پوزیشن',
          instructionEn:
              'Start on your hands and knees with wrists directly under shoulders and knees under hips.',
          instructionUr:
              'اپنے ہاتھوں اور گھٹنوں کے بل آ جائیں۔ ہاتھ کندھوں کے نیچے اور گھٹنے کولہوں کے نیچے رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Arch Back (Cow Pose)',
          titleUr: 'کمر کو نیچے جھکائیں',
          instructionEn:
              'Inhale slowly, gently lower your belly toward the mat, and lift your gaze forward.',
          instructionUr:
              'آہستہ سانس اندر لیں، پیٹ کو ہلکا سا نیچے کریں اور سینہ اور نظر سامنے اٹھائیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Round Spine (Cat Pose)',
          titleUr: 'کمر کو اوپر گول کریں',
          instructionEn:
              'Exhale smoothly, tuck your chin toward your chest, and round your back gently upward.',
          instructionUr:
              'سانس باہر نکالتے ہوئے ٹھوڑی سینے کی طرف لائیں اور کمر کو آہستہ سے اوپر گول کریں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Return to Neutral',
          titleUr: 'واپس سیدھی حالت میں آئیں',
          instructionEn:
              'Return to a flat, neutral back, breathe calmly, and rest before repeating.',
          instructionUr:
              'واپس سیدھی اور آرام دہ حالت میں آئیں، پرسکون سانس لیں اور آرام کریں۔',
        ),
      ],
    ),
    GuidedExercise(
      id: 'ex_knee_to_chest',
      painAreaKey: 'back',
      targetSeverityTier: PainSeverityTier.moderate,
      nameEn: 'Single Knee-to-Chest Stretch',
      nameUr: 'گھٹنے کو سینے تک لانے کی ورزش',
      targetAreaEn: 'Lower Back & Hip Mobility',
      targetAreaUr: 'نچلی کمر اور کولہے کی لچک',
      summaryEn:
          'Controlled lumbar decompression stretch to reduce moderate lower back tightness.',
      summaryUr:
          'درمیانے کمر درد میں نچلی کمر کا دباؤ کم کرنے کے لیے گھٹنے کو سینے تک لانے کی ورزش۔',
      repsGuidanceEn: '3 sets per leg • Hold 10s • Rest 15s',
      repsGuidanceUr: 'ہر ٹانگ سے 3 بار • 10 سیکنڈ روکیں • 15 سیکنڈ آرام',
      safetyTipEn:
          'Keep your opposite foot flat on the mat. Stop immediately if pain worsens.',
      safetyTipUr:
          'دوسرا پاؤں زمین پر سیدھا رکھیں۔ اگر درد بڑھے تو فوراً رک جائیں۔',
      animationType: ExerciseAnimationType.kneeToChest,
      holdSeconds: 10,
      restSeconds: 15,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Lie Flat on Back',
          titleUr: 'سیدھے لیٹ جائیں',
          instructionEn:
              'Lie comfortably on your back with both knees bent and feet flat on the floor.',
          instructionUr:
              'کمر کے بل آرام سے لیٹ جائیں، دونوں گھٹنے موڑ لیں اور پاؤں زمین پر رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Draw One Knee In',
          titleUr: 'ایک گھٹنا سینے کی طرف لائیں',
          instructionEn:
              'Slowly bring one knee toward your chest and support behind your thigh with both hands.',
          instructionUr:
              'آہستہ سے ایک گھٹنے کو سینے کی طرف لائیں اور دونوں ہاتھوں سے ران کے پیچھے سے پکڑیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Hold Gently & Breathe',
          titleUr: 'ہلکا کھنچاؤ محسوس کریں',
          instructionEn:
              'Keep your lower back relaxed against the floor and breathe deeply during the hold.',
          instructionUr:
              'نچلی کمر کو زمین پر پرسکون رکھیں اور روکنے کے دوران گہرا سانس لیتے رہیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Lower & Switch Sides',
          titleUr: 'ٹانگ نیچے رکھیں اور بدلیں',
          instructionEn:
              'Slowly lower your foot back to the mat and repeat gently on the opposite leg.',
          instructionUr:
              'آہستہ سے پاؤں واپس زمین پر رکھیں اور دوسری ٹانگ سے یہی عمل دہرائیں۔',
        ),
      ],
    ),
    // MILD (1-3)
    GuidedExercise(
      id: 'ex_bird_dog',
      painAreaKey: 'back',
      targetSeverityTier: PainSeverityTier.mild,
      nameEn: 'Bird-Dog Core Stability',
      nameUr: 'برڈ ڈاگ کمر اور کور مضبوطی کی ورزش',
      targetAreaEn: 'Core & Lumbar Stabilizers',
      targetAreaUr: 'کمر اور پیٹ کے پٹھوں کی مضبوطی',
      summaryEn:
          'Active strengthening exercise that builds spinal stability and protects the lower back.',
      summaryUr:
          'ہلکے کمر درد میں ریڑھ کی ہڈی کو مضبوط اور متوازن بنانے کے لیے بہترین ورزش۔',
      repsGuidanceEn: '8 reps per side • 2 sets • Hold 6s',
      repsGuidanceUr: 'ہر طرف 8 بار • 2 سیٹ • 6 سیکنڈ روکیں',
      safetyTipEn:
          'Keep your hips level without twisting. Stop immediately if pain worsens.',
      safetyTipUr:
          'کولہوں کو برابر رکھیں اور کمر کو نہ مروڑیں۔ درد بڑھے تو رک جائیں۔',
      animationType: ExerciseAnimationType.catCow,
      holdSeconds: 6,
      restSeconds: 12,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Neutral Tabletop',
          titleUr: 'سیدھی ٹیبل ٹاپ پوزیشن',
          instructionEn:
              'Begin on hands and knees with a flat, neutral back and gently engaged core muscles.',
          instructionUr:
              'ہاتھوں اور گھٹنوں کے بل آ جائیں، کمر بالکل سیدھی رکھیں اور پیٹ کے پٹھے ہلکے سخت کریں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Extend Opposite Arm & Leg',
          titleUr: 'مخالف بازو اور ٹانگ سیدھی کریں',
          instructionEn:
              'Slowly reach your right arm forward and extend your left leg straight back in line with your torso.',
          instructionUr:
              'آہستہ سے دایاں بازو آگے اور بائیں ٹانگ پیچھے کی طرف کمر کی سیدھ میں پھیلائیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Hold Balanced Line',
          titleUr: 'توازن کے ساتھ روکیں',
          instructionEn:
              'Keep your gaze down at the mat and hold steady for 6 seconds without sagging.',
          instructionUr:
              'نظر نیچے میٹ پر رکھیں اور کمر کو جھکائے بغیر چھ سیکنڈ تک توازن برقرار رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Return & Switch Sides',
          titleUr: 'واپس آئیں اور طرف بدلیں',
          instructionEn:
              'Lower slowly to tabletop, rest, and repeat with the opposite arm and leg.',
          instructionUr:
              'آہستہ سے واپس ابتدائی حالت میں آئیں، آرام کریں اور دوسری طرف سے دہرائیں۔',
        ),
      ],
    ),
    GuidedExercise(
      id: 'ex_glute_bridge',
      painAreaKey: 'back',
      targetSeverityTier: PainSeverityTier.mild,
      nameEn: 'Active Glute Bridges',
      nameUr: 'گلوٹ برج کمر مضبوطی کی ورزش',
      targetAreaEn: 'Glutes, Hamstrings & Lower Back Support',
      targetAreaUr: 'کولہے اور نچلی کمر کی طاقت',
      summaryEn:
          'Strengthens hip and glute muscles to take daily mechanical load off the lower spine.',
      summaryUr:
          'کولہوں اور ٹانگوں کے پٹھوں کو مضبوط بنا کر کمر پر پڑنے والا دباؤ کم کرتی ہے۔',
      repsGuidanceEn: '10 controlled reps • 2 sets • Hold 5s',
      repsGuidanceUr: '10 آہستہ بار • 2 سیٹ • 5 سیکنڈ روکیں',
      safetyTipEn:
          'Lift only until shoulders, hips, and knees align; avoid hyperextending the lower back.',
      safetyTipUr:
          'کولہوں کو صرف کندھوں اور گھٹنوں کی سیدھ تک اٹھائیں، کمر کو زیادہ نہ موڑیں۔',
      animationType: ExerciseAnimationType.pelvicTilt,
      holdSeconds: 5,
      restSeconds: 12,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Lie Back, Knees Bent',
          titleUr: 'لیٹ جائیں اور گھٹنے موڑیں',
          instructionEn:
              'Lie on your back with knees bent, feet hip-width apart, and arms relaxed at your sides.',
          instructionUr:
              'کمر کے بل لیٹ جائیں، گھٹنے موڑ لیں اور پاؤں کولہوں کے برابر فاصلے پر رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Lift Hips Smoothly',
          titleUr: 'کولہوں کو آہستہ اوپر اٹھائیں',
          instructionEn:
              'Press through your heels and squeeze your glutes to lift your hips into a straight line.',
          instructionUr:
              'ایڑیوں پر ہلکا دباؤ ڈالیں اور کولہوں کو آہستہ سے اوپر اٹھا کر سیدھی لکیر بنائیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Hold Bridge Steady',
          titleUr: 'اوپر پانچ سیکنڈ روکیں',
          instructionEn:
              'Keep your ribs relaxed and hold steady at the top for 5 seconds.',
          instructionUr:
              'سانس روکے بغیر اوپر پانچ سیکنڈ کے لیے اس پوزیشن کو برقرار رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Lower Slowly & Rest',
          titleUr: 'آہستہ نیچے رکھیں اور آرام کریں',
          instructionEn:
              'Lower your spine smoothly back to the mat one segment at a time and rest.',
          instructionUr:
              'آہستہ سے کمر کو واپس میٹ پر رکھیں اور اگلی بار سے پہلے آرام کریں۔',
        ),
      ],
    ),

    // ==================== NECK ====================
    // SEVERE (7-10)
    GuidedExercise(
      id: 'ex_neck_rest_breath',
      painAreaKey: 'neck',
      targetSeverityTier: PainSeverityTier.severe,
      nameEn: 'Supported Neck Unloading & Shoulder Drop',
      nameUr: 'گردن کے آرام اور کندھے ڈھیلے چھوڑنے کی ورزش',
      targetAreaEn: 'Cervical Spine (Acute Relief)',
      targetAreaUr: 'گردن (شدید درد میں نرم آرام)',
      summaryEn:
          'Gentle zero-strain relaxation to calm acute neck spasms and upper-shoulder guarding.',
      summaryUr:
          'شدید گردن درد میں بغیر کسی دباؤ کے کندھوں اور گردن کا کھنچاؤ کم کرنے کی نرم مشق۔',
      repsGuidanceEn: '5 calm cycles • Hold 5s • Rest 15s',
      repsGuidanceUr: '5 پرسکون بار • 5 سیکنڈ روکیں • 15 سیکنڈ آرام',
      safetyTipEn:
          'Stop immediately if dizziness, tingling, or worsening pain occurs and consult a physiotherapist.',
      safetyTipUr:
          'چکر، جھنجھناہٹ یا درد بڑھنے پر فوراً رک جائیں اور فزیو تھراپسٹ سے مشورہ کریں۔',
      animationType: ExerciseAnimationType.chinTuck,
      holdSeconds: 5,
      restSeconds: 15,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Sit Supported & Upright',
          titleUr: 'سہارے کے ساتھ سیدھے بیٹھیں',
          instructionEn:
              'Sit back comfortably in a chair with your back supported and hands resting on your lap.',
          instructionUr:
              'کرسی پر کمر کے سہارے آرام سے بیٹھ جائیں اور ہاتھ گود میں ڈھیلے رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Inhale & Let Shoulders Drop',
          titleUr: 'سانس لیں اور کندھے نیچے ڈھیلے چھوڑیں',
          instructionEn:
              'Take a slow breath in, then exhale and consciously drop both shoulders down away from your ears.',
          instructionUr:
              'آہستہ سانس اندر لیں اور باہر نکالتے ہوئے دونوں کندھوں کو کانوں سے نیچے ڈھیلا چھوڑ دیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Hold Relaxed Alignment',
          titleUr: 'پانچ سیکنڈ پرسکون رکیں',
          instructionEn:
              'Keep your jaw unclenched and head balanced gently over your spine for 5 seconds.',
          instructionUr:
              'جبڑے کو ڈھیلا رکھیں اور پانچ سیکنڈ تک گردن کو سیدھی اور آرام دہ حالت میں رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Rest Quietly',
          titleUr: 'آرام کریں',
          instructionEn:
              'Rest calmly for 15 seconds while breathing smoothly before repeating.',
          instructionUr:
              'اگلی بار سے پہلے پندرہ سیکنڈ تک پرسکون سانس لیتے ہوئے آرام کریں۔',
        ),
      ],
    ),
    // MODERATE (4-6)
    GuidedExercise(
      id: 'ex_chin_tuck',
      painAreaKey: 'neck',
      targetSeverityTier: PainSeverityTier.moderate,
      nameEn: 'Seated Chin Tucks',
      nameUr: 'ٹھوڑی اندر کھینچنے کی ورزش',
      targetAreaEn: 'Cervical Alignment & Mobility',
      targetAreaUr: 'گردن کے مہروں کی سیدھ',
      summaryEn:
          'Controlled cervical retraction to relieve moderate neck stiffness and forward-head posture.',
      summaryUr:
          'درمیانے گردن درد میں گردن کے جھکاؤ کو درست کرنے کی منظم ورزش۔',
      repsGuidanceEn: '8–10 reps • Hold 6s • Rest 12s',
      repsGuidanceUr: '8 سے 10 بار • 6 سیکنڈ روکیں • 12 سیکنڈ آرام',
      safetyTipEn:
          'Keep eyes level; stop immediately if pain worsens and consult a physiotherapist.',
      safetyTipUr:
          'نظر سامنے رکھیں۔ درد بڑھے تو فوراً رک جائیں اور فزیو تھراپسٹ سے مشورہ کریں۔',
      animationType: ExerciseAnimationType.chinTuck,
      holdSeconds: 6,
      restSeconds: 12,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Sit Upright & Relax',
          titleUr: 'سیدھے بیٹھ جائیں',
          instructionEn:
              'Sit tall in a supportive chair with shoulders relaxed and eyes looking straight ahead.',
          instructionUr:
              'کرسی پر کمر سیدھی کر کے بیٹھیں، کندھے ڈھیلے چھوڑ دیں اور سامنے دیکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Glide Chin Straight Back',
          titleUr: 'ٹھوڑی کو پیچھے کھینچیں',
          instructionEn:
              'Gently glide your chin straight backward without tipping your head up or down.',
          instructionUr:
              'سر کو اوپر نیچے کیے بغیر آہستہ سے ٹھوڑی کو سیدھا پیچھے کی طرف کھینچیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Hold Steady',
          titleUr: 'چھ سیکنڈ روکیں',
          instructionEn:
              'Hold this aligned posture calmly for 6 seconds while breathing normally.',
          instructionUr:
              'جبڑے کو سخت کیے بغیر چھ سیکنڈ تک اسی حالت میں رکیں اور آرام سے سانس لیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Relax Forward',
          titleUr: 'آرام سے چھوڑ دیں',
          instructionEn:
              'Slowly release back to neutral and rest before the next repetition.',
          instructionUr:
              'آہستہ سے گردن کو واپس آرام دہ حالت میں لے آئیں اور تھوڑا آرام کریں۔',
        ),
      ],
    ),
    GuidedExercise(
      id: 'ex_neck_tilt',
      painAreaKey: 'neck',
      targetSeverityTier: PainSeverityTier.moderate,
      nameEn: 'Gentle Neck Side Tilt',
      nameUr: 'گردن کو اطراف میں جھکانے کی ورزش',
      targetAreaEn: 'Side Neck & Upper Trapezius',
      targetAreaUr: 'گردن کے اطراف اور بالائی کندھے',
      summaryEn:
          'Controlled side-bending stretch to release moderate neck and upper shoulder tightness.',
      summaryUr:
          'درمیانے گردن درد میں اطراف کے پٹھوں کا اکڑاؤ دور کرنے کی نرم ورزش۔',
      repsGuidanceEn: '5 tilts per side • Hold 10s • Rest 15s',
      repsGuidanceUr: 'ہر طرف 5 بار • 10 سیکنڈ روکیں • 15 سیکنڈ آرام',
      safetyTipEn:
          'Never force the stretch. Stop immediately if pain worsens and consult a physiotherapist.',
      safetyTipUr:
          'زبردستی گردن نہ کھینچیں۔ درد بڑھے تو فوراً رک جائیں اور فزیو تھراپسٹ سے مشورہ کریں۔',
      animationType: ExerciseAnimationType.neckSideTilt,
      holdSeconds: 10,
      restSeconds: 15,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Relax Shoulders',
          titleUr: 'کندھے ڈھیلے رکھیں',
          instructionEn:
              'Sit upright with feet flat on the floor and drop your shoulders away from your ears.',
          instructionUr:
              'سیدھے بیٹھ جائیں، پاؤں زمین پر رکھیں اور کندھوں کو نیچے اور ڈھیلا چھوڑ دیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Tilt Ear Toward Shoulder',
          titleUr: 'کان کو کندھے کی طرف جھکائیں',
          instructionEn:
              'Slowly tilt your right ear toward your right shoulder while keeping your face forward.',
          instructionUr:
              'چہرہ سامنے رکھتے ہوئے آہستہ سے دایاں کان دائیں کندھے کی طرف جھکائیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Hold Mild Stretch',
          titleUr: 'ہلکا کھنچاؤ روکیں',
          instructionEn:
              'Hold for 10 seconds feeling a gentle stretch along the opposite side of your neck.',
          instructionUr:
              'دس سیکنڈ تک روکیں اور گردن کی دوسری طرف ہلکا سا آرام دہ کھنچاؤ محسوس کریں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Return Center & Switch',
          titleUr: 'درمیان میں آئیں اور دوسری طرف کریں',
          instructionEn:
              'Bring your head smoothly back to center, rest, then tilt gently to the left side.',
          instructionUr:
              'سر کو آہستہ سے واپس درمیان میں لائیں، آرام کریں اور پھر بائیں طرف کریں۔',
        ),
      ],
    ),
    // MILD (1-3)
    GuidedExercise(
      id: 'ex_neck_isometric',
      painAreaKey: 'neck',
      targetSeverityTier: PainSeverityTier.mild,
      nameEn: 'Isometric Neck Strengthening',
      nameUr: 'گردن کے پٹھوں کی مضبوطی کی ورزش',
      targetAreaEn: 'Deep Neck Stabilizers (Strength)',
      targetAreaUr: 'گردن کے پٹھوں کی طاقت',
      summaryEn:
          'Light hand-resisted isometric holds to build neck endurance for mild stiffness recovery.',
      summaryUr:
          'ہلکے گردن درد میں ہاتھ کے ہلکے سہارے سے گردن کے پٹھوں کو مضبوط بنانے کی ورزش۔',
      repsGuidanceEn: '5 holds each side • Hold 6s • Rest 10s',
      repsGuidanceUr: 'ہر طرف 5 بار • 6 سیکنڈ روکیں • 10 سیکنڈ آرام',
      safetyTipEn:
          'Use only light 20–30% pressure; stop immediately if pain worsens.',
      safetyTipUr:
          'صرف ہلکا دباؤ استعمال کریں، زور نہ لگائیں۔ درد بڑھے تو رک جائیں۔',
      animationType: ExerciseAnimationType.neckSideTilt,
      holdSeconds: 6,
      restSeconds: 10,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Place Palm Against Temple',
          titleUr: 'ہتھیلی سر کے پہلو پر رکھیں',
          instructionEn:
              'Sit tall and place your right palm gently against the right side of your head.',
          instructionUr:
              'سیدھے بیٹھ جائیں اور دائیں ہاتھ کی ہتھیلی نرمی سے سر کے دائیں پہلو پر رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Press Gently Without Moving',
          titleUr: 'سر کو ہلائے بغیر ہلکا دباؤ ڈالیں',
          instructionEn:
              'Press your head lightly into your palm while resisting with your hand so your neck stays still.',
          instructionUr:
              'ہتھیلی پر ہلکا سا دباؤ ڈالیں اور ہاتھ سے روکیں تاکہ گردن سیدھی اور ساکت رہے۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Hold Light Engagement',
          titleUr: 'چھ سیکنڈ روکیں',
          instructionEn:
              'Maintain steady gentle tension for 6 seconds while breathing comfortably.',
          instructionUr:
              'آرام سے سانس لیتے ہوئے چھ سیکنڈ تک ہلکا دباؤ برقرار رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Relax & Switch Side',
          titleUr: 'چھوڑ دیں اور دوسری طرف کریں',
          instructionEn:
              'Release smoothly, rest for 10 seconds, and repeat on the opposite side.',
          instructionUr:
              'آہستہ سے ہاتھ ہٹائیں، دس سیکنڈ آرام کریں اور دوسری طرف سے دہرائیں۔',
        ),
      ],
    ),

    // ==================== SHOULDER ====================
    // SEVERE (7-10)
    GuidedExercise(
      id: 'ex_codman_pendulum',
      painAreaKey: 'shoulder',
      targetSeverityTier: PainSeverityTier.severe,
      nameEn: "Codman's Pendulum Swing",
      nameUr: 'کوڈمین پینڈولم کندھے کی ورزش',
      targetAreaEn: 'Shoulder Joint (Passive Acute Care)',
      targetAreaUr: 'کندھے کا جوڑ (شدید درد میں نرم حرکت)',
      summaryEn:
          'Gravity-assisted passive pendulum swing to gently mobilize an acutely painful shoulder.',
      summaryUr:
          'شدید کندھے کے درد میں بغیر زور لگائے بازو کو ڈھیلا چھوڑ کر ہلکی حرکت دینے کی ورزش۔',
      repsGuidanceEn: '8–10 small swings • Hold 6s • Rest 15s',
      repsGuidanceUr: '8 سے 10 چھوٹے جھولے • 15 سیکنڈ آرام',
      safetyTipEn:
          'Let your arm hang completely loose. Stop immediately if pain worsens and consult a physiotherapist.',
      safetyTipUr:
          'بازو کو بالکل ڈھیلا چھوڑ دیں۔ درد بڑھے تو فوراً رک جائیں اور فزیو تھراپسٹ سے مشورہ کریں۔',
      animationType: ExerciseAnimationType.pendulumSwing,
      holdSeconds: 6,
      restSeconds: 15,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Support & Lean Forward',
          titleUr: 'سہارا لے کر آگے جھکیں',
          instructionEn:
              'Rest your unaffected hand on a sturdy table and lean forward gently with a flat back.',
          instructionUr:
              'اپنا صحیح ہاتھ مضبوط میز پر رکھیں اور کمر سیدھی رکھتے ہوئے ہلکا سا آگے جھک جائیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Let Arm Hang Loose',
          titleUr: 'متاثرہ بازو ڈھیلا لٹکائیں',
          instructionEn:
              'Allow your affected arm to hang straight down completely relaxed toward the floor.',
          instructionUr:
              'متاثرہ بازو کو بالکل ڈھیلا چھوڑ کر نیچے کی طرف لٹکنے دیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Gentle Pendulum Swings',
          titleUr: 'آہستہ سے جھولنے دیں',
          instructionEn:
              'Shift your body weight gently so the relaxed arm swings in small, pain-free arcs.',
          instructionUr:
              'جسم کو ہلکا سا حرکت دے کر بازو کو چھوٹے اور آرام دہ جھولے کی طرح ہلائیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Slow Down & Rest',
          titleUr: 'آہستہ رکیں اور آرام کریں',
          instructionEn:
              'Let the arm stop naturally, stand upright slowly, and rest for 15 seconds.',
          instructionUr:
              'بازو کو قدرتی طور پر رکنے دیں، آہستہ سیدھے کھڑے ہوں اور پندرہ سیکنڈ آرام کریں۔',
        ),
      ],
    ),
    // MODERATE (4-6)
    GuidedExercise(
      id: 'ex_wall_walk',
      painAreaKey: 'shoulder',
      targetSeverityTier: PainSeverityTier.moderate,
      nameEn: 'Assisted Wall-Walk Stretch',
      nameUr: 'دیوار پر انگلیاں چلا کر بازو اٹھانے کی ورزش',
      targetAreaEn: 'Shoulder Elevation (Assisted Mobility)',
      targetAreaUr: 'کندھے کی بلندی اور لچک',
      summaryEn:
          'Active-assisted upward reach using a wall for support to restore moderate shoulder stiffness.',
      summaryUr:
          'درمیانے کندھے کے درد میں دیوار کے سہارے بازو کو آہستہ اوپر لے جانے کی ورزش۔',
      repsGuidanceEn: '8 slow reaches • Hold 10s • Rest 15s',
      repsGuidanceUr: '8 آہستہ بار • 10 سیکنڈ روکیں • 15 سیکنڈ آرام',
      safetyTipEn:
          'Keep your shoulder blade relaxed down. Stop immediately if pinching pain occurs.',
      safetyTipUr:
          'کندھے کو اوپر نہ اچکائیں۔ چبھن یا درد ہو تو فوراً رک جائیں۔',
      animationType: ExerciseAnimationType.wallWalk,
      holdSeconds: 10,
      restSeconds: 15,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Face the Wall',
          titleUr: 'دیوار کے سامنے کھڑے ہوں',
          instructionEn:
              'Stand an arm-length from a smooth wall and place your fingertips lightly against it.',
          instructionUr:
              'دیوار سے ایک بازو کے فاصلے پر کھڑے ہوں اور انگلیوں کے پورے نرمی سے دیوار پر رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Walk Fingers Upward',
          titleUr: 'انگلیاں آہستہ اوپر چلائیں',
          instructionEn:
              'Slowly walk your fingers upward along the wall as high as comfortable without pain.',
          instructionUr:
              'بغیر درد کے جتنا آرام سے ممکن ہو، انگلیوں کو دیوار پر آہستہ آہستہ اوپر لے جائیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Hold Comfortable Reach',
          titleUr: 'اوپر دس سیکنڈ روکیں',
          instructionEn:
              'Pause at your comfortable peak height for 10 seconds while breathing calmly.',
          instructionUr:
              'اپنی آرام دہ بلندی پر دس سیکنڈ کے لیے رکیں اور پرسکون سانس لیتے رہیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Walk Down Slowly',
          titleUr: 'آہستہ نیچے لائیں',
          instructionEn:
              'Walk your fingers smoothly back down the wall and rest your arm at your side.',
          instructionUr:
              'انگلیوں کو آہستہ سے واپس نیچے لائیں اور بازو کو پہلو میں آرام دیں۔',
        ),
      ],
    ),
    // MILD (1-3)
    GuidedExercise(
      id: 'ex_shoulder_abduction',
      painAreaKey: 'shoulder',
      targetSeverityTier: PainSeverityTier.mild,
      nameEn: 'Active Shoulder Abduction',
      nameUr: 'بازو کو اطراف سے اوپر اٹھانے کی ورزش',
      targetAreaEn: 'Shoulder Strengthening & Active ROM',
      targetAreaUr: 'کندھے کی طاقت اور مکمل حرکت',
      summaryEn:
          'Active range-of-motion and deltoid strengthening for mild shoulder pain and recovery.',
      summaryUr:
          'ہلکے کندھے کے درد میں بازو کی طاقت اور حرکت کی حد بڑھانے کی منظم ورزش۔',
      repsGuidanceEn: '10 controlled reps • 2 sets • Hold 5s',
      repsGuidanceUr: '10 آہستہ بار • 2 سیٹ • 5 سیکنڈ روکیں',
      safetyTipEn:
          'Keep your thumb pointing upward. Stop immediately if pain worsens and consult a physiotherapist.',
      safetyTipUr:
          'انگوٹھا اوپر رکھیں۔ درد بڑھے تو فوراً رک جائیں اور فزیو تھراپسٹ سے مشورہ کریں۔',
      animationType: ExerciseAnimationType.shoulderAbduction,
      holdSeconds: 5,
      restSeconds: 12,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Stand Tall',
          titleUr: 'سیدھے کھڑے ہوں',
          instructionEn:
              'Stand upright with arms resting comfortably at your sides and thumbs facing forward.',
          instructionUr:
              'سیدھے کھڑے ہو جائیں، دونوں بازو پہلو میں رکھیں اور انگوٹھے سامنے کی طرف ہوں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Raise Arm Out to Side',
          titleUr: 'بازو کو اطراف سے اوپر اٹھائیں',
          instructionEn:
              'Slowly lift your arm out to the side with a straight elbow up to shoulder height.',
          instructionUr:
              'کہنی سیدھی رکھتے ہوئے آہستہ سے بازو کو اطراف سے کندھے کی بلندی تک اٹھائیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Pause at Peak',
          titleUr: 'اوپر تھوڑا رکیں',
          instructionEn:
              'Keep your shoulder blade relaxed downward and hold steady at the top.',
          instructionUr:
              'کندھے کو کان کی طرف نہ اچکائیں اور اوپر چند سیکنڈ کے لیے رکیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Lower with Control',
          titleUr: 'آہستہ نیچے لائیں',
          instructionEn:
              'Lower your arm smoothly back to your side over 3 seconds without dropping it.',
          instructionUr:
              'تین سیکنڈ میں آہستہ اور قابو کے ساتھ بازو کو واپس نیچے لے آئیں۔',
        ),
      ],
    ),

    // ==================== KNEE ====================
    // SEVERE (7-10)
    GuidedExercise(
      id: 'ex_seated_heel_slide',
      painAreaKey: 'knee',
      targetSeverityTier: PainSeverityTier.severe,
      nameEn: 'Seated Heel Slides',
      nameUr: 'بیٹھ کر ایڑی سرکانے کی ورزش',
      targetAreaEn: 'Knee Joint (Gentle Low-Load Mobility)',
      targetAreaUr: 'گھٹنے کا جوڑ (شدید درد میں نرم حرکت)',
      summaryEn:
          'Unloaded seated knee glide to gently ease acute stiffness without weight-bearing stress.',
      summaryUr:
          'شدید گھٹنے کے درد میں وزن ڈالے بغیر جوڑ کو نرم حرکت دینے کی محفوظ ورزش۔',
      repsGuidanceEn: '8–10 gentle slides • Hold 5s • Rest 15s',
      repsGuidanceUr: '8 سے 10 نرم بار • 5 سیکنڈ روکیں • 15 سیکنڈ آرام',
      safetyTipEn:
          'Stop immediately if sharp catching or worsening pain occurs and consult a physiotherapist.',
      safetyTipUr:
          'گھٹنے میں تیز چبھن یا درد بڑھنے پر فوراً رک جائیں اور فزیو تھراپسٹ سے مشورہ کریں۔',
      animationType: ExerciseAnimationType.seatedHeelSlide,
      holdSeconds: 5,
      restSeconds: 15,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Sit with Support',
          titleUr: 'سہارے کے ساتھ بیٹھیں',
          instructionEn:
              'Sit near the front of a sturdy chair with your back straight and feet on the floor.',
          instructionUr:
              'مضبوط کرسی پر کمر سیدھی کر کے بیٹھیں اور دونوں پاؤں زمین پر رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Slide Heel Back',
          titleUr: 'ایڑی کو پیچھے سرکائیں',
          instructionEn:
              'Slowly slide your affected heel backward under the chair to gently bend your knee.',
          instructionUr:
              'آہستہ سے متاثرہ ٹانگ کی ایڑی کو کرسی کے نیچے پیچھے سرکائیں تاکہ گھٹنا نرمی سے مڑے۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Hold Comfortable Bend',
          titleUr: 'پانچ سیکنڈ روکیں',
          instructionEn:
              'Hold the comfortable bend for 5 seconds while keeping your hips level.',
          instructionUr:
              'کولہوں کو سیدھا رکھتے ہوئے پانچ سیکنڈ تک آرام دہ موڑ پر رکیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Slide Forward & Rest',
          titleUr: 'ایڑی آگے سرکائیں اور آرام کریں',
          instructionEn:
              'Smoothly slide your heel forward to straighten your knee and rest for 15 seconds.',
          instructionUr:
              'آہستہ سے ایڑی آگے سرکا کر گھٹنے کو سیدھا کریں اور پندرہ سیکنڈ آرام کریں۔',
        ),
      ],
    ),
    // MODERATE (4-6)
    GuidedExercise(
      id: 'ex_straight_leg_raise',
      painAreaKey: 'knee',
      targetSeverityTier: PainSeverityTier.moderate,
      nameEn: 'Straight-Leg Raise',
      nameUr: 'سیدھی ٹانگ اوپر اٹھانے کی ورزش',
      targetAreaEn: 'Quadriceps & Knee Stabilization',
      targetAreaUr: 'ران کے پٹھے اور گھٹنے کا سہارا',
      summaryEn:
          'Builds front thigh support for moderate knee pain without bending the knee under load.',
      summaryUr:
          'درمیانے گھٹنے کے درد میں گھٹنے پر دباؤ ڈالے بغیر ران کے پٹھوں کو مضبوط بنانے کی ورزش۔',
      repsGuidanceEn: '10 reps per leg • 2 sets • Hold 5s',
      repsGuidanceUr: 'ہر ٹانگ سے 10 بار • 2 سیٹ • 5 سیکنڈ روکیں',
      safetyTipEn:
          'Keep your lower back flat. Stop immediately if knee pain increases.',
      safetyTipUr:
          'کمر کو زمین سے لگا کر رکھیں۔ اگر گھٹنے میں درد بڑھے تو فوراً رک جائیں۔',
      animationType: ExerciseAnimationType.straightLegRaise,
      holdSeconds: 5,
      restSeconds: 12,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Lie Back & Bend One Knee',
          titleUr: 'لیٹ جائیں اور ایک گھٹنا موڑیں',
          instructionEn:
              'Lie on your back with one knee bent for support and the exercise leg completely straight.',
          instructionUr:
              'کمر کے بل لیٹ جائیں، ایک گھٹنا سہارے کے لیے موڑیں اور دوسری ٹانگ سیدھی رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Tighten Thigh & Lift',
          titleUr: 'ران کے پٹھے سخت کر کے ٹانگ اٹھائیں',
          instructionEn:
              'Tighten your front thigh muscle and slowly lift the straight leg to bent-knee height.',
          instructionUr:
              'ران کا پٹھا ہلکا سخت کریں اور سیدھی ٹانگ کو آہستہ سے مڑے ہوئے گھٹنے کی بلندی تک اٹھائیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Pause at Top',
          titleUr: 'اوپر روکیں',
          instructionEn:
              'Hold steady calmly without arching your lower back.',
          instructionUr:
              'کمر کو اوپر اٹھائے بغیر چند سیکنڈ کے لیے ٹانگ کو روک کر رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Lower Slowly',
          titleUr: 'آہستہ نیچے رکھیں',
          instructionEn:
              'Lower your straight leg gently back to the mat and rest briefly.',
          instructionUr:
              'آہستہ سے سیدھی ٹانگ کو واپس زمین پر رکھیں اور تھوڑا آرام کریں۔',
        ),
      ],
    ),
    // MILD (1-3)
    GuidedExercise(
      id: 'ex_mini_squat',
      painAreaKey: 'knee',
      targetSeverityTier: PainSeverityTier.mild,
      nameEn: 'Controlled Mini-Squats',
      nameUr: 'ہلکے منی اسکواٹس (گھٹنوں کی مضبوطی)',
      targetAreaEn: 'Knee & Thigh Strengthening',
      targetAreaUr: 'گھٹنوں اور رانوں کی مضبوطی',
      summaryEn:
          'Shallow weight-bearing strengthening exercise for mild knee discomfort and functional stability.',
      summaryUr:
          'ہلکے گھٹنے کے درد میں ٹانگوں اور گھٹنوں کو مضبوط کرنے کے لیے ہلکے منی اسکواٹس۔',
      repsGuidanceEn: '10 shallow reps • 2 sets • Hold 5s',
      repsGuidanceUr: '10 ہلکے بار • 2 سیٹ • 5 سیکنڈ روکیں',
      safetyTipEn:
          'Keep knees aligned over toes and bend only 30–40 degrees. Stop if pain worsens.',
      safetyTipUr:
          'گھٹنوں کو پاؤں کی سیدھ میں رکھیں اور زیادہ نیچے نہ جھکیں۔ درد بڑھے تو رک جائیں۔',
      animationType: ExerciseAnimationType.miniSquat,
      holdSeconds: 5,
      restSeconds: 15,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Stand Shoulder-Width Apart',
          titleUr: 'پاؤں کندھوں کے برابر کھول کر کھڑے ہوں',
          instructionEn:
              'Stand tall near a chair or counter for light balance support with feet shoulder-width apart.',
          instructionUr:
              'توازن کے لیے کرسی یا دیوار کے قریب کھڑے ہوں اور پاؤں کندھوں کے برابر کھول لیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Bend Knees Slightly',
          titleUr: 'گھٹنے ہلکے سے موڑیں',
          instructionEn:
              'Slowly lower your hips a few inches as if beginning to sit, keeping your chest upright.',
          instructionUr:
              'سینہ سیدھا رکھتے ہوئے آہستہ سے گھٹنوں کو ہلکا سا موڑیں جیسے کرسی پر بیٹھنے لگے ہوں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Hold Balanced Squat',
          titleUr: 'توازن کے ساتھ روکیں',
          instructionEn:
              'Hold this shallow bend for 5 seconds with weight evenly distributed across your heels.',
          instructionUr:
              'ایڑیوں پر برابر وزن رکھتے ہوئے پانچ سیکنڈ کے لیے اس پوزیشن میں رکیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Stand Smoothly & Rest',
          titleUr: 'سیدھے کھڑے ہوں اور آرام کریں',
          instructionEn:
              'Push gently through your heels to stand tall again and rest briefly.',
          instructionUr:
              'ایڑیوں پر ہلکا زور دے کر واپس سیدھے کھڑے ہو جائیں اور آرام کریں۔',
        ),
      ],
    ),

    // ==================== WRIST / ARM ====================
    // SEVERE (7-10)
    GuidedExercise(
      id: 'ex_finger_glide',
      painAreaKey: 'wrist',
      targetSeverityTier: PainSeverityTier.severe,
      nameEn: 'Gentle Finger & Tendon Glides',
      nameUr: 'انگلیوں اور کلائی کی نرم حرکت',
      targetAreaEn: 'Wrist & Hand (Acute Relief)',
      targetAreaUr: 'کلائی اور ہاتھ (شدید درد میں نرم حرکت)',
      summaryEn:
          'Zero-load finger curling and opening to ease acute wrist swelling and tendon tension.',
      summaryUr:
          'شدید کلائی درد میں بغیر دباؤ ڈالے انگلیوں کو آہستہ کھولنے اور بند کرنے کی نرم ورزش۔',
      repsGuidanceEn: '8 gentle glides • Hold 5s • Rest 15s',
      repsGuidanceUr: '8 نرم بار • 5 سیکنڈ روکیں • 15 سیکنڈ آرام',
      safetyTipEn:
          'Keep wrist completely straight and relaxed; stop if numbness or pain increases.',
      safetyTipUr:
          'کلائی بالکل سیدھی اور ڈھیلی رکھیں۔ سن پن یا درد بڑھے تو رک جائیں۔',
      animationType: ExerciseAnimationType.wristStretch,
      holdSeconds: 5,
      restSeconds: 15,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Support Forearm on Table',
          titleUr: 'بازو میز پر رکھیں',
          instructionEn:
              'Rest your forearm comfortably on a cushion or table with your wrist neutral.',
          instructionUr:
              'اپنے بازو کو آرام سے میز یا تکیے پر رکھیں اور کلائی کو سیدھا رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Gently Curl Fingers',
          titleUr: 'انگلیاں نرمی سے موڑیں',
          instructionEn:
              'Slowly bend your fingers into a soft, loose hook without squeezing tightly.',
          instructionUr:
              'بغیر سختی کے انگلیوں کو آہستہ سے نرم مٹھی کی طرح ہلکا سا موڑیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Hold Softly',
          titleUr: 'پانچ سیکنڈ روکیں',
          instructionEn:
              'Hold this relaxed position for 5 seconds without straining the wrist.',
          instructionUr:
              'کلائی پر زور ڈالے بغیر پانچ سیکنڈ تک آرام سے روکیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Open Hand & Rest',
          titleUr: 'ہاتھ کھولیں اور آرام کریں',
          instructionEn:
              'Straighten your fingers gently and rest for 15 seconds.',
          instructionUr:
              'انگلیوں کو آہستہ سے سیدھا کریں اور پندرہ سیکنڈ آرام کریں۔',
        ),
      ],
    ),
    // MODERATE (4-6)
    GuidedExercise(
      id: 'ex_wrist_stretch',
      painAreaKey: 'wrist',
      targetSeverityTier: PainSeverityTier.moderate,
      nameEn: 'Gentle Wrist Flexor Stretch',
      nameUr: 'کلائی اور بازو کی کھنچاؤ ورزش',
      targetAreaEn: 'Wrist & Forearm (Assisted Stretch)',
      targetAreaUr: 'کلائی اور اگلا بازو',
      summaryEn:
          'Controlled stretch to relieve moderate stiffness and strain across the wrist and forearm.',
      summaryUr:
          'درمیانے کلائی درد اور اکڑاؤ کو کم کرنے کے لیے آرام دہ کھنچاؤ ورزش۔',
      repsGuidanceEn: '3 sets per hand • Hold 10s • Rest 15s',
      repsGuidanceUr: 'ہر ہاتھ سے 3 بار • 10 سیکنڈ روکیں • 15 سیکنڈ آرام',
      safetyTipEn:
          'Use gentle fingertip pressure only. Stop immediately if numbness or pain worsens.',
      safetyTipUr:
          'انگلیوں سے ہلکا دباؤ ڈالیں۔ سن پن یا درد بڑھے تو فوراً رک جائیں۔',
      animationType: ExerciseAnimationType.wristStretch,
      holdSeconds: 10,
      restSeconds: 15,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Extend Arm Forward',
          titleUr: 'بازو سامنے سیدھا کریں',
          instructionEn:
              'Extend your arm straight out in front of you at shoulder height with palm facing up.',
          instructionUr:
              'اپنا بازو کندھے کی سیدھ میں سامنے پھیلائیں اور ہتھیلی اوپر کی طرف رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Gently Extend Wrist',
          titleUr: 'انگلیوں کو آہستہ پیچھے کریں',
          instructionEn:
              'With your other hand, gently draw your fingers downward until you feel a mild stretch.',
          instructionUr:
              'دوسرے ہاتھ سے انگلیوں کو آہستہ سے نیچے اور اپنی طرف کھینچیں تاکہ ہلکا کھنچاؤ محسوس ہو۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Hold & Breathe',
          titleUr: 'دس سیکنڈ روکیں',
          instructionEn:
              'Hold smoothly for 10 seconds while keeping your elbow comfortably straight.',
          instructionUr:
              'کہنی سیدھی رکھتے ہوئے دس سیکنڈ تک آرام سے روکیں اور سانس لیتے رہیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Release & Rest',
          titleUr: 'آہستہ چھوڑ دیں اور آرام کریں',
          instructionEn:
              'Release gently and rest your hand for 15 seconds before repeating.',
          instructionUr:
              'ہاتھ کو آہستہ سے چھوڑ دیں اور پندرہ سیکنڈ آرام کر کے دوبارہ کریں۔',
        ),
      ],
    ),
    // MILD (1-3)
    GuidedExercise(
      id: 'ex_wrist_curl',
      painAreaKey: 'wrist',
      targetSeverityTier: PainSeverityTier.mild,
      nameEn: 'Active Wrist Strengthening Curls',
      nameUr: 'کلائی کی مضبوطی کی ورزش',
      targetAreaEn: 'Wrist & Forearm Strength',
      targetAreaUr: 'کلائی اور بازو کی طاقت',
      summaryEn:
          'Active flexion-extension strengthening to restore grip endurance in mild wrist recovery.',
      summaryUr:
          'ہلکے کلائی درد میں گرفت اور بازو کے پٹھوں کو مضبوط بنانے کی ورزش۔',
      repsGuidanceEn: '10 controlled reps • 2 sets • Hold 5s',
      repsGuidanceUr: '10 آہستہ بار • 2 سیٹ • 5 سیکنڈ روکیں',
      safetyTipEn:
          'Start with no weight or a very light water bottle; stop if sharp pain develops.',
      safetyTipUr:
          'بغیر وزن یا ہلکی بوتل سے شروع کریں، تیز درد ہو تو فوراً رک جائیں۔',
      animationType: ExerciseAnimationType.wristStretch,
      holdSeconds: 5,
      restSeconds: 12,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Rest Forearm on Table',
          titleUr: 'بازو میز کے کنارے پر رکھیں',
          instructionEn:
              'Support your forearm on a table with your wrist hanging freely just past the edge.',
          instructionUr:
              'بازو کو میز پر رکھیں اور کلائی کو کنارے سے تھوڑا باہر آزاد چھوڑ دیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Curl Wrist Upward Slowly',
          titleUr: 'کلائی کو آہستہ اوپر موڑیں',
          instructionEn:
              'Slowly lift your hand upward by bending only at the wrist joint.',
          instructionUr:
              'بازو کو ہلائے بغیر صرف کلائی کے جوڑ سے ہاتھ کو آہستہ اوپر اٹھائیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Hold at Top',
          titleUr: 'اوپر پانچ سیکنڈ روکیں',
          instructionEn:
              'Pause steadily at the top for 5 seconds to engage your forearm muscles.',
          instructionUr:
              'بازو کے پٹھوں کو مضبوط کرنے کے لیے اوپر پانچ سیکنڈ رکیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Lower Slowly & Rest',
          titleUr: 'آہستہ نیچے لائیں اور آرام کریں',
          instructionEn:
              'Lower smoothly back to the start position and rest before repeating.',
          instructionUr:
              'آہستہ سے ہاتھ واپس نیچے لائیں اور اگلی بار سے پہلے آرام کریں۔',
        ),
      ],
    ),

    // ==================== ANKLE / FOOT ====================
    // SEVERE (7-10)
    GuidedExercise(
      id: 'ex_ankle_pump',
      painAreaKey: 'ankle',
      targetSeverityTier: PainSeverityTier.severe,
      nameEn: 'Gentle Ankle Pumps',
      nameUr: 'ٹخنے کی نرم حرکت کی ورزش',
      targetAreaEn: 'Ankle Joint (Acute Relief)',
      targetAreaUr: 'ٹخنہ اور پاؤں (شدید درد میں نرم حرکت)',
      summaryEn:
          'Unloaded ankle pumping while resting to reduce acute stiffness and improve circulation.',
      summaryUr:
          'شدید ٹخنے کے درد میں وزن ڈالے بغیر خون کی روانی بہتر بنانے کی نرم ورزش۔',
      repsGuidanceEn: '10 smooth pumps • Hold 5s • Rest 15s',
      repsGuidanceUr: '10 آہستہ بار • 5 سیکنڈ روکیں • 15 سیکنڈ آرام',
      safetyTipEn:
          'Move within a comfortable range. Stop immediately if swelling or sharp pain increases.',
      safetyTipUr:
          'آرام دہ حد میں حرکت کریں۔ سوجن یا تیز درد بڑھے تو فوراً رک جائیں۔',
      animationType: ExerciseAnimationType.anklePump,
      holdSeconds: 5,
      restSeconds: 15,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Sit or Lie Comfortably',
          titleUr: 'آرام سے بیٹھیں یا لیٹیں',
          instructionEn:
              'Sit or lie down with your leg supported and your heel free to move comfortably.',
          instructionUr:
              'آرام سے بیٹھیں یا لیٹ جائیں اور ٹانگ کو سہارا دے کر ایڑی کو حرکت کے لیے آزاد رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Point Toes Away',
          titleUr: 'پاؤں کو آگے جھکائیں',
          instructionEn:
              'Slowly point your toes downward away from your body as far as comfortable.',
          instructionUr:
              'آہستہ سے پاؤں اور انگلیوں کو آگے اور نیچے کی طرف جھکائیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Pull Toes Toward Shin',
          titleUr: 'پاؤں کو اپنی طرف کھینچیں',
          instructionEn:
              'Smoothly pull your toes upward toward your shin and hold for 5 seconds.',
          instructionUr:
              'اب پاؤں کو آہستہ سے اوپر اپنی طرف کھینچیں اور پانچ سیکنڈ روکیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Relax & Rest',
          titleUr: 'ڈھیلا چھوڑیں اور آرام کریں',
          instructionEn:
              'Relax your foot completely and rest for 15 seconds before repeating.',
          instructionUr:
              'پاؤں کو بالکل ڈھیلا چھوڑ دیں اور پندرہ سیکنڈ آرام کریں۔',
        ),
      ],
    ),
    // MODERATE (4-6)
    GuidedExercise(
      id: 'ex_calf_stretch',
      painAreaKey: 'ankle',
      targetSeverityTier: PainSeverityTier.moderate,
      nameEn: 'Towel-Assisted Calf & Ankle Stretch',
      nameUr: 'تولیے کے سہارے پنڈلی اور ٹخنے کی ورزش',
      targetAreaEn: 'Calf & Ankle Flexibility',
      targetAreaUr: 'پنڈلی اور ٹخنے کی لچک',
      summaryEn:
          'Controlled seated towel stretch to restore ankle dorsiflexion during moderate recovery.',
      summaryUr:
          'درمیانے ٹخنے کے درد میں بیٹھ کر تولیے کی مدد سے پنڈلی اور ٹخنے کی لچک بڑھانے کی ورزش۔',
      repsGuidanceEn: '3 sets • Hold 10s • Rest 15s',
      repsGuidanceUr: '3 سیٹ • 10 سیکنڈ روکیں • 15 سیکنڈ آرام',
      safetyTipEn:
          'Pull gently without jerking; stop immediately if pain worsens.',
      safetyTipUr:
          'تولیے کو نرمی سے کھینچیں، جھٹکا نہ دیں۔ درد بڑھے تو رک جائیں۔',
      animationType: ExerciseAnimationType.anklePump,
      holdSeconds: 10,
      restSeconds: 15,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Loop Towel Around Foot',
          titleUr: 'پاؤں کے گرد تولیہ لپیٹیں',
          instructionEn:
              'Sit with your leg straight out and loop a rolled towel around the ball of your foot.',
          instructionUr:
              'ٹانگ سیدھی کر کے بیٹھ جائیں اور پاؤں کے اگلے حصے کے گرد تولیہ لپیٹ لیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Draw Foot Gently Back',
          titleUr: 'پاؤں کو آہستہ اپنی طرف کھینچیں',
          instructionEn:
              'Keep your knee straight and gently pull the towel ends toward you until you feel a mild calf stretch.',
          instructionUr:
              'گھٹنا سیدھا رکھتے ہوئے تولیے کو نرمی سے اپنی طرف کھینچیں تاکہ پنڈلی میں ہلکا کھنچاؤ محسوس ہو۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Hold Stretch Calmly',
          titleUr: 'دس سیکنڈ روکیں',
          instructionEn:
              'Hold smoothly for 10 seconds while breathing comfortably.',
          instructionUr:
              'آرام سے سانس لیتے ہوئے دس سیکنڈ تک کھنچاؤ برقرار رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Release & Rest',
          titleUr: 'ڈھیلا چھوڑیں اور آرام کریں',
          instructionEn:
              'Loosen the towel, relax your ankle, and rest for 15 seconds.',
          instructionUr:
              'تولیہ ڈھیلا چھوڑ دیں اور پندرہ سیکنڈ آرام کر کے دوبارہ کریں۔',
        ),
      ],
    ),
    // MILD (1-3)
    GuidedExercise(
      id: 'ex_heel_raise',
      painAreaKey: 'ankle',
      targetSeverityTier: PainSeverityTier.mild,
      nameEn: 'Standing Supported Heel Raises',
      nameUr: 'کھڑے ہو کر ایڑیاں اٹھانے کی ورزش',
      targetAreaEn: 'Ankle & Calf Strengthening',
      targetAreaUr: 'ٹخنے اور پنڈلی کی مضبوطی',
      summaryEn:
          'Active standing calf strengthening for mild ankle pain and balance recovery.',
      summaryUr:
          'ہلکے ٹخنے کے درد میں پنڈلی اور ٹخنے کے پٹھوں کو مضبوط کرنے کی ورزش۔',
      repsGuidanceEn: '10 slow raises • 2 sets • Hold 5s',
      repsGuidanceUr: '10 آہستہ بار • 2 سیٹ • 5 سیکنڈ روکیں',
      safetyTipEn:
          'Hold a sturdy chair for balance; stop immediately if ankle pain worsens.',
      safetyTipUr:
          'توازن کے لیے مضبوط کرسی پکڑ لیں۔ ٹخنے میں درد بڑھے تو فوراً رک جائیں۔',
      animationType: ExerciseAnimationType.miniSquat,
      holdSeconds: 5,
      restSeconds: 12,
      steps: [
        ExerciseStepGuide(
          stepNumber: 1,
          titleEn: 'Stand Holding Chair Back',
          titleUr: 'کرسی کا سہارا لے کر کھڑے ہوں',
          instructionEn:
              'Stand tall behind a sturdy chair with light fingertip support and feet hip-width apart.',
          instructionUr:
              'مضبوط کرسی کے پیچھے سیدھے کھڑے ہوں، ہلکا سہارا لیں اور پاؤں برابر فاصلے پر رکھیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 2,
          titleEn: 'Lift Heels Slowly',
          titleUr: 'ایڑیاں آہستہ اوپر اٹھائیں',
          instructionEn:
              'Rise slowly onto the balls of both feet while keeping your ankles straight.',
          instructionUr:
              'ٹخنوں کو سیدھا رکھتے ہوئے آہستہ سے پنجوں کے بل ایڑیاں اوپر اٹھائیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 3,
          titleEn: 'Hold at Top',
          titleUr: 'اوپر پانچ سیکنڈ روکیں',
          instructionEn:
              'Hold steadily at the top for 5 seconds without rolling your ankles outward.',
          instructionUr:
              'توازن برقرار رکھتے ہوئے اوپر پانچ سیکنڈ کے لیے رکیں۔',
        ),
        ExerciseStepGuide(
          stepNumber: 4,
          titleEn: 'Lower Heels Smoothly',
          titleUr: 'ایڑیاں آہستہ نیچے رکھیں',
          instructionEn:
              'Lower your heels smoothly back to the floor and rest before the next repetition.',
          instructionUr:
              'آہستہ سے ایڑیاں واپس زمین پر رکھیں اور اگلی بار سے پہلے آرام کریں۔',
        ),
      ],
    ),
  ];

  static GuidedExercise? findById(String id) {
    for (final ex in catalog) {
      if (ex.id == id) return ex;
    }
    return null;
  }

  /// Analyzes English, Urdu, or Roman Urdu pain input (or body-map selection)
  /// and returns STRICTLY DISTINCT exercises for Severe (7–10), Moderate (4–6),
  /// and Mild (1–3) pain levels.
  static PainAnalysisResult analyzeAndRecommend({
    required String inputText,
    String? selectedAreaKey,
    int severity = 5,
  }) {
    final tier = PainSeverityTier.fromScore(severity);
    final normalized = inputText.trim().toLowerCase();
    String? matchedKey = selectedAreaKey;

    if (matchedKey == null || matchedKey.isEmpty) {
      var bestScore = 0;
      for (final entry in _keywordsByArea.entries) {
        var score = 0;
        for (final kw in entry.value) {
          if (normalized.contains(kw)) {
            score += kw.length >= 5 ? 2 : 1;
          }
        }
        if (score > bestScore) {
          bestScore = score;
          matchedKey = entry.key;
        }
      }
    }

    if (matchedKey == null) {
      return PainAnalysisResult(
        matched: false,
        painAreaKey: 'unrecognized',
        severityTier: tier,
        conditionEn: 'Area Not Clearly Identified',
        conditionUr: 'درد کی جگہ واضح نہیں ہوئی',
        exercises: const [],
        severeWarning: tier == PainSeverityTier.severe,
      );
    }

    final area = painAreas.firstWhere(
      (a) => a.key == matchedKey,
      orElse: () => painAreas.first,
    );

    // STRICT tier filtering — zero overlap between Mild, Moderate, and Severe.
    final strictlyMatched = catalog
        .where(
          (e) => e.painAreaKey == area.key && e.targetSeverityTier == tier,
        )
        .toList(growable: false);

    return PainAnalysisResult(
      matched: strictlyMatched.isNotEmpty,
      painAreaKey: area.key,
      severityTier: tier,
      conditionEn: area.conditionEn,
      conditionUr: area.conditionUr,
      exercises: strictlyMatched,
      severeWarning: tier == PainSeverityTier.severe,
    );
  }
}
