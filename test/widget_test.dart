import 'package:flutter_test/flutter_test.dart';
import 'package:physio_assistant/core/localization/app_language.dart';
import 'package:physio_assistant/domain/models/patient_profile.dart';
import 'package:physio_assistant/domain/models/recommendation_result.dart';
import 'package:physio_assistant/domain/models/session_record.dart';
import 'package:physio_assistant/services/monitoring/joint_angle_calculator.dart';
import 'package:physio_assistant/services/monitoring/repetition_fsm.dart';
import 'package:physio_assistant/services/monitoring/safety_controller.dart';
import 'package:physio_assistant/services/recommendation/recommendation_service.dart';
import 'package:physio_assistant/services/voice/voice_feedback_service.dart';

void main() {
  group('JointAngleCalculator (TC-CV-01, TC-CV-02)', () {
    test('computes 90-degree angle for perpendicular vectors', () {
      const a = PoseLandmarkPoint(x: 0, y: 1, confidence: 0.9);
      const b = PoseLandmarkPoint(x: 0, y: 0, confidence: 0.9);
      const c = PoseLandmarkPoint(x: 1, y: 0, confidence: 0.9);

      final angle = JointAngleCalculator.computeAngleDegrees(a: a, b: b, c: c);
      expect(angle, isNotNull);
      expect(angle!, closeTo(90.0, 0.01));
    });

    test('returns null when landmark confidence is below threshold', () {
      const a = PoseLandmarkPoint(x: 0, y: 1, confidence: 0.2);
      const b = PoseLandmarkPoint(x: 0, y: 0, confidence: 0.9);
      const c = PoseLandmarkPoint(x: 1, y: 0, confidence: 0.9);

      expect(
        JointAngleCalculator.computeAngleDegrees(a: a, b: b, c: c),
        isNull,
      );
    });
  });

  group('RepetitionFsm (TC-REP-01, TC-REP-02)', () {
    test('counts exactly one repetition for a valid full cycle', () {
      final fsm = RepetitionFsm(startThresholdDeg: 20, peakThresholdDeg: 90);

      expect(fsm.update(15), isFalse); // REST
      expect(fsm.update(45), isFalse); // DESCENT
      expect(fsm.update(95), isFalse); // PEAK
      expect(fsm.update(50), isFalse); // RETURNING
      expect(fsm.update(18), isTrue); // COMMITTED -> REST
      expect(fsm.completedReps, 1);
    });

    test('does not count partial movement or tracking loss', () {
      final fsm = RepetitionFsm(startThresholdDeg: 20, peakThresholdDeg: 90);

      fsm.update(15);
      fsm.update(55);
      fsm.update(null); // tracking lost
      fsm.update(15); // back to rest
      expect(fsm.completedReps, 0);
    });
  });

  group('SafetyController (TC-SAFE-01)', () {
    test('pauses when severe facial cue persists > 2.0s and requires explicit resume', () {
      final controller = SafetyController();
      final t0 = DateTime(2026, 1, 1, 10, 0, 0);

      expect(
        controller.evaluateFacialCue(
          tier: PainCueTier.severe,
          timestamp: t0,
          facialAnalysisConsented: true,
        ),
        isFalse,
      );
      expect(
        controller.evaluateFacialCue(
          tier: PainCueTier.severe,
          timestamp: t0.add(const Duration(milliseconds: 2100)),
          facialAnalysisConsented: true,
        ),
        isTrue,
      );
      expect(controller.isSafetyPaused, isTrue);

      controller.confirmExplicitResume();
      expect(controller.isSafetyPaused, isFalse);
    });
  });

  group('VoiceFeedbackService (TC-AUD-01)', () {
    test('debounces equivalent routine prompts for 3.5 seconds', () {
      final voice = VoiceFeedbackService();
      const prompt = LocalizedPrompt(
        promptId: 'POSTURE_BACK_STRAIGHT',
        isSafetyCritical: false,
        textByLanguage: {AppLanguage.english: 'Keep your back straight.'},
        audioAssetByLanguage: {},
      );
      final t0 = DateTime(2026, 1, 1, 10, 0, 0);

      expect(
        voice.dispatchPrompt(
          prompt: prompt,
          language: AppLanguage.english,
          now: t0,
        ),
        'Keep your back straight.',
      );
      expect(
        voice.dispatchPrompt(
          prompt: prompt,
          language: AppLanguage.english,
          now: t0.add(const Duration(seconds: 2)),
        ),
        isNull,
      );
      expect(
        voice.dispatchPrompt(
          prompt: prompt,
          language: AppLanguage.english,
          now: t0.add(const Duration(seconds: 4)),
        ),
        'Keep your back straight.',
      );
    });
  });

  group('RecommendationService (TC-ML-02)', () {
    test('returns safe no-result when required intake fields are missing', () async {
      final service = RecommendationService(UnconfiguredModelAdapter());
      const incompleteProfile = PatientProfile(
        profileId: 'p1',
        preferredLanguage: AppLanguage.english,
      );

      final result = await service.recommend(incompleteProfile);
      expect(result.status, RecommendationStatus.noResultInvalidInput);
      expect(result.hasCandidate, isFalse);
    });
  });
}
