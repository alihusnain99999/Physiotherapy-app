import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:physio_assistant/core/localization/app_language.dart';
import 'package:physio_assistant/domain/models/patient_account.dart';
import 'package:physio_assistant/services/storage/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('DatabaseHelper (SQLite SRDS Schema, FK Cascade & Isolation)', () {
    test('creates all SRDS tables, enforces foreign keys, and scopes queries by profile_id', () async {
      final tempDir =
          await Directory.systemTemp.createTemp('physio_db_helper_test_');
      final dbPath = p.join(tempDir.path, DatabaseHelper.databaseName);
      final helper = DatabaseHelper.forTest(
        dbPath: dbPath,
        factory: databaseFactoryFfi,
      );

      try {
        final db = await helper.database;

        // 1. Verify PRAGMA foreign_keys = ON
        final fkRows = await db.rawQuery('PRAGMA foreign_keys');
        expect(fkRows.first.values.first, 1);

        // 2. Verify all required tables exist
        final tables = (await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table'",
        ))
            .map((r) => r['name'] as String)
            .toSet();
        expect(
          tables,
          containsAll(<String>[
            DatabaseHelper.tableUsers,
            DatabaseHelper.tableAppSession,
            DatabaseHelper.tablePatients,
            DatabaseHelper.tableConsents,
            DatabaseHelper.tableIntakeRecords,
            DatabaseHelper.tableExerciseSessions,
          ]),
        );

        // 3. Insert two users and profiles
        await helper.insertUser(
          userId: 'u1',
          email: 'p1@example.com',
          passwordHash: 'salt1\$hash1',
          createdAt: DateTime(2026, 12, 12),
        );
        await helper.insertUser(
          userId: 'u2',
          email: 'p2@example.com',
          passwordHash: 'salt2\$hash2',
          createdAt: DateTime(2026, 12, 12),
        );

        final p1 = await helper.upsertPatientProfile(
          userId: 'u1',
          name: 'Patient One',
          age: 29,
          weight: 68.0,
          gender: 'Female',
          preferredLanguage: AppLanguage.english,
          audioSpeed: 0.5,
        );
        final p2 = await helper.upsertPatientProfile(
          userId: 'u2',
          name: 'Patient Two',
          age: 40,
          gender: 'Male',
          preferredLanguage: AppLanguage.urdu,
        );

        // 4. Insert consent, intake record, and exercise session for p1 only
        await helper.recordConsent(
          profileId: p1,
          purpose: 'facial_analysis',
          granted: true,
        );
        await helper.insertIntakeRecord(
          profileId: p1,
          record: PainConsultationRecord(
            recordId: 'intake_1',
            createdAt: DateTime(2026, 12, 12, 9, 30),
            languageCode: 'en',
            reportedText: 'Lower back pain',
            detectedConditionEn: 'Lower Back Pain',
            detectedConditionUr: 'کمر کا درد',
            painAreaKey: 'back',
            painSeverity: 5,
            recommendedExerciseIds: const ['ex_cat_cow', 'ex_knee_to_chest'],
          ),
          painSeverityLabel: 'Moderate',
          recommendedCategory: 'Sub-Acute / Assisted Mobility',
        );
        await helper.insertExerciseSession(
          profileId: p1,
          session: ExerciseCompletionRecord(
            completionId: 'sess_1',
            exerciseId: 'ex_cat_cow',
            completedAt: DateTime(2026, 12, 12, 9, 45),
            prePainScore: 5,
            postPainScore: 3,
            feedback: PostExerciseFeedback.feltGood,
            status: 'completed',
          ),
          exerciseName: 'Cat-Cow Spinal Stretch',
          painLevel: 'Moderate (4–6)',
        );

        // 5. Verify profile_id scoping
        expect((await helper.getIntakeRecordsForProfile(p1)).length, 1);
        expect(await helper.getIntakeRecordsForProfile(p2), isEmpty);
        expect((await helper.getExerciseSessionsForProfile(p1)).length, 1);
        expect(await helper.getExerciseSessionsForProfile(p2), isEmpty);
        expect(
          await helper.getLatestConsentGranted(
            profileId: p1,
            purpose: 'facial_analysis',
          ),
          isTrue,
        );

        // 6. Close and reopen database to verify disk persistence
        await helper.close();
        final reopened = DatabaseHelper.forTest(
          dbPath: dbPath,
          factory: databaseFactoryFfi,
        );
        final acc1 = await reopened.loadAccountByUserId('u1');
        expect(acc1, isNotNull);
        expect(acc1!.fullName, 'Patient One');
        expect(acc1.weightKg, 68.0);
        expect(acc1.audioSpeedPreference, 0.5);
        expect(acc1.facialConsentGranted, isTrue);
        expect(acc1.history.length, 1);
        expect(acc1.completions.length, 1);

        // 7. Verify ON DELETE CASCADE removes patient, consents, intakes, sessions for u1
        await reopened.deleteUser('u1');
        expect(await reopened.getUserById('u1'), isNull);
        expect(await reopened.getPatientByUserId('u1'), isNull);
        expect(await reopened.getIntakeRecordsForProfile(p1), isEmpty);
        expect(await reopened.getExerciseSessionsForProfile(p1), isEmpty);
        expect(await reopened.getConsentsForProfile(p1), isEmpty);
        // u2 remains untouched
        expect(await reopened.getUserById('u2'), isNotNull);

        await reopened.close();
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });
}
