import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:physio_assistant/core/localization/app_language.dart';
import 'package:physio_assistant/domain/models/guided_exercise.dart';
import 'package:physio_assistant/domain/models/patient_account.dart';
import 'package:physio_assistant/services/recommendation/pain_exercise_recommender.dart';
import 'package:physio_assistant/services/storage/database_helper.dart';
import 'package:physio_assistant/services/storage/local_account_store.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('LocalAccountStore (Auth, Profile, History & Completions via SQLite)', () {
    test(
      'persists accounts, history, and before/after exercise completions across SQLite reopen',
      () async {
        final tempDir =
            await Directory.systemTemp.createTemp('physio_sqlite_test_');
        final dbPath = p.join(tempDir.path, 'physio_assistant.db');
        final db1 = DatabaseHelper.forTest(
          dbPath: dbPath,
          factory: databaseFactoryFfi,
        );

        try {
          final store = LocalAccountStore(databaseHelper: db1);

          final signUp = await store.signUp(
            email: 'ali@example.com',
            password: 'securePassword123',
          );
          expect(signUp.success, isTrue);
          expect(signUp.account!.isProfileComplete, isFalse);

          final profile = await store.savePatientProfile(
            fullName: 'Ali Hussnain',
            age: 22,
            weightKg: 70.5,
            gender: 'Male',
            preferredLanguage: AppLanguage.urdu,
            facialConsentGranted: true,
          );
          expect(profile.isProfileComplete, isTrue);
          expect(profile.weightKg, 70.5);
          expect(profile.facialConsentGranted, isTrue);

          await store.addConsultationRecord(
            PainConsultationRecord(
              recordId: 'r1',
              createdAt: DateTime(2026, 12, 12, 12, 0),
              languageCode: 'ur',
              reportedText: 'میری کمر میں درد ہے',
              detectedConditionEn: 'Lower Back Pain',
              detectedConditionUr: 'کمر کا درد',
              painAreaKey: 'back',
              painSeverity: 6,
              recommendedExerciseIds: const ['ex_cat_cow', 'ex_knee_to_chest'],
            ),
          );

          final now = DateTime.now();
          final afterComp = await store.addExerciseCompletion(
            ExerciseCompletionRecord(
              completionId: 'c1',
              exerciseId: 'ex_cat_cow',
              completedAt: now,
              prePainScore: 6,
              postPainScore: 4,
              feedback: PostExerciseFeedback.feltGood,
            ),
          );
          expect(afterComp.isCompletedToday('ex_cat_cow', now), isTrue);
          expect(afterComp.completedExerciseIdsToday(now).length, 1);

          await store.logout();
          await db1.close();

          final db2 = DatabaseHelper.forTest(
            dbPath: dbPath,
            factory: databaseFactoryFfi,
          );
          final reloadedStore = LocalAccountStore(databaseHelper: db2);
          final login = await reloadedStore.login(
            email: 'ali@example.com',
            password: 'securePassword123',
          );
          expect(login.success, isTrue);
          expect(login.account!.fullName, 'Ali Hussnain');
          expect(login.account!.history.length, 1);
          expect(login.account!.completions.length, 1);
          expect(login.account!.completions.first.prePainScore, 6);
          expect(login.account!.completions.first.postPainScore, 4);
          await db2.close();
        } finally {
          await tempDir.delete(recursive: true);
        }
      },
    );
  });

  group('PainExerciseRecommender (Bilingual & Severity-Adaptive)', () {
    test('recommends only gentle acute/passive exercises for Severe back pain', () {
      final result = PainExerciseRecommender.analyzeAndRecommend(
        inputText: 'Severe lower back pain',
        severity: 9,
      );
      expect(result.matched, isTrue);
      expect(result.severityTier, PainSeverityTier.severe);
      expect(result.severeWarning, isTrue);
      expect(
        result.exercises.every(
          (e) => e.targetSeverityTier == PainSeverityTier.severe,
        ),
        isTrue,
      );
      expect(result.exercises.map((e) => e.id), contains('ex_pelvic_tilt'));
    });

    test('prioritizes strengthening/active ROM for Mild knee pain', () {
      final result = PainExerciseRecommender.analyzeAndRecommend(
        inputText: 'میرے گھٹنے میں ہلکا درد ہے',
        severity: 2,
      );
      expect(result.matched, isTrue);
      expect(result.severityTier, PainSeverityTier.mild);
      expect(result.severeWarning, isFalse);
      expect(result.exercises.first.id, 'ex_mini_squat');
    });

    test('prioritizes sub-acute assisted mobility for Moderate shoulder pain', () {
      final result = PainExerciseRecommender.analyzeAndRecommend(
        inputText: 'mere kandhe mein dard hai',
        severity: 5,
      );
      expect(result.matched, isTrue);
      expect(result.severityTier, PainSeverityTier.moderate);
      expect(result.exercises.first.id, 'ex_wall_walk');
    });

    test('supports body-map selection directly without typed text', () {
      final result = PainExerciseRecommender.analyzeAndRecommend(
        inputText: '',
        selectedAreaKey: 'neck',
        severity: 8,
      );
      expect(result.matched, isTrue);
      expect(result.painAreaKey, 'neck');
      expect(result.exercises.first.id, 'ex_neck_rest_breath');
    });

    test('returns strictly distinct exercise sets for Mild, Moderate, and Severe across every body part', () {
      for (final area in PainExerciseRecommender.painAreas) {
        final mild = PainExerciseRecommender.analyzeAndRecommend(
          inputText: '',
          selectedAreaKey: area.key,
          severity: 2,
        );
        final moderate = PainExerciseRecommender.analyzeAndRecommend(
          inputText: '',
          selectedAreaKey: area.key,
          severity: 5,
        );
        final severe = PainExerciseRecommender.analyzeAndRecommend(
          inputText: '',
          selectedAreaKey: area.key,
          severity: 8,
        );

        final mildIds = mild.exercises.map((e) => e.id).toSet();
        final modIds = moderate.exercises.map((e) => e.id).toSet();
        final sevIds = severe.exercises.map((e) => e.id).toSet();

        expect(mildIds, isNotEmpty, reason: '${area.key} mild must not be empty');
        expect(modIds, isNotEmpty, reason: '${area.key} moderate must not be empty');
        expect(sevIds, isNotEmpty, reason: '${area.key} severe must not be empty');

        expect(mildIds.intersection(modIds), isEmpty,
            reason: '${area.key} mild & moderate must not overlap');
        expect(mildIds.intersection(sevIds), isEmpty,
            reason: '${area.key} mild & severe must not overlap');
        expect(modIds.intersection(sevIds), isEmpty,
            reason: '${area.key} moderate & severe must not overlap');
      }
    });
  });
}
