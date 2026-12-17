import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/localization/app_language.dart';
import '../../domain/models/patient_account.dart';

/// Singleton SQLite helper for `physio_assistant.db` matching SRDS Section 12.1
/// & 12.2 with enforced foreign keys (`PRAGMA foreign_keys = ON`):
/// - `users`: registered account credentials (`password_hash` salted SHA-256)
/// - `app_session`: active logged-in `user_id` across restarts
/// - `patients`: patient profiles linked via `user_id` FK
/// - `consents`: explicit patient consents (`granted` 0/1) linked via `profile_id`
/// - `intake_records`: bilingual symptom & pain reports linked via `profile_id`
/// - `exercise_sessions`: completed/paused exercise records linked via `profile_id`
class DatabaseHelper {
  DatabaseHelper._internal({this.customDbPath, this.customFactory});

  static final DatabaseHelper instance = DatabaseHelper._internal();

  /// Creates an isolated instance for unit/integration tests (e.g. with
  /// `sqflite_common_ffi` and a temporary file or in-memory path).
  factory DatabaseHelper.forTest({
    required String dbPath,
    DatabaseFactory? factory,
  }) {
    return DatabaseHelper._internal(
      customDbPath: dbPath,
      customFactory: factory,
    );
  }

  static const String databaseName = 'physio_assistant.db';
  static const int databaseVersion = 1;

  static const String tableUsers = 'users';
  static const String tableAppSession = 'app_session';
  static const String tablePatients = 'patients';
  static const String tableConsents = 'consents';
  static const String tableIntakeRecords = 'intake_records';
  static const String tableExerciseSessions = 'exercise_sessions';

  static const String _activeUserSessionKey = 'active_user_id';

  final String? customDbPath;
  final DatabaseFactory? customFactory;

  Database? _db;

  bool get isOpen => _db != null && _db!.isOpen;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    _db = await _openDatabase();
    return _db!;
  }

  Future<void> init() async {
    await database;
  }

  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
    }
    _db = null;
  }

  Future<Database> _openDatabase() async {
    final factory = customFactory ?? databaseFactory;
    final String dbPath;
    if (customDbPath != null) {
      dbPath = customDbPath!;
    } else {
      final basePath = await factory.getDatabasesPath();
      dbPath = p.join(basePath, databaseName);
    }

    return factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableUsers (
        user_id TEXT PRIMARY KEY,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableAppSession (
        session_key TEXT PRIMARY KEY,
        session_value TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE $tablePatients (
        profile_id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        age INTEGER NOT NULL,
        weight REAL,
        gender TEXT NOT NULL,
        preferred_language TEXT NOT NULL DEFAULT 'en',
        audio_speed REAL NOT NULL DEFAULT 0.75,
        medical_notes TEXT,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES $tableUsers(user_id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableConsents (
        consent_id TEXT PRIMARY KEY,
        profile_id TEXT NOT NULL,
        purpose TEXT NOT NULL,
        granted INTEGER NOT NULL DEFAULT 0,
        granted_at TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES $tablePatients(profile_id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableIntakeRecords (
        intake_id TEXT PRIMARY KEY,
        profile_id TEXT NOT NULL,
        pain_location TEXT NOT NULL,
        pain_severity TEXT NOT NULL,
        pain_score_before INTEGER NOT NULL,
        symptom_input TEXT NOT NULL,
        language_code TEXT NOT NULL DEFAULT 'en',
        detected_condition_en TEXT NOT NULL DEFAULT '',
        detected_condition_ur TEXT NOT NULL DEFAULT '',
        recommended_category TEXT NOT NULL,
        recommended_exercises_json TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES $tablePatients(profile_id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableExerciseSessions (
        session_id TEXT PRIMARY KEY,
        profile_id TEXT NOT NULL,
        exercise_id TEXT NOT NULL,
        exercise_name TEXT NOT NULL,
        pain_level TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'completed',
        feedback TEXT NOT NULL,
        pain_score_before INTEGER NOT NULL DEFAULT 5,
        pain_score_after INTEGER NOT NULL,
        completed_at TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES $tablePatients(profile_id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_intake_profile_created ON $tableIntakeRecords(profile_id, created_at DESC)',
    );
    await db.execute(
      'CREATE INDEX idx_sessions_profile_completed ON $tableExerciseSessions(profile_id, completed_at DESC)',
    );
    await db.execute(
      'CREATE INDEX idx_consents_profile_purpose ON $tableConsents(profile_id, purpose)',
    );
  }

  // ==================== APP SESSION (`app_session`) ====================

  Future<String?> getActiveUserId() async {
    final db = await database;
    final rows = await db.query(
      tableAppSession,
      where: 'session_key = ?',
      whereArgs: [_activeUserSessionKey],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['session_value'] as String?;
  }

  Future<void> setActiveUserId(String? userId) async {
    final db = await database;
    if (userId == null) {
      await db.delete(
        tableAppSession,
        where: 'session_key = ?',
        whereArgs: [_activeUserSessionKey],
      );
    } else {
      await db.insert(
        tableAppSession,
        {
          'session_key': _activeUserSessionKey,
          'session_value': userId,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  // ==================== USERS (`users`) ====================

  Future<void> insertUser({
    required String userId,
    required String email,
    required String passwordHash,
    required DateTime createdAt,
  }) async {
    final db = await database;
    await db.insert(
      tableUsers,
      {
        'user_id': userId,
        'email': email.trim().toLowerCase(),
        'password_hash': passwordHash,
        'created_at': createdAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<Map<String, Object?>?> findUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      tableUsers,
      where: 'LOWER(email) = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<Map<String, Object?>?> getUserById(String userId) async {
    final db = await database;
    final rows = await db.query(
      tableUsers,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> deleteUser(String userId) async {
    final db = await database;
    final active = await getActiveUserId();
    if (active == userId) {
      await setActiveUserId(null);
    }
    await db.delete(
      tableUsers,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  // ==================== PATIENTS (`patients`) ====================

  Future<Map<String, Object?>?> getPatientByUserId(String userId) async {
    final db = await database;
    final rows = await db.query(
      tablePatients,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<String> upsertPatientProfile({
    required String userId,
    required String name,
    required int age,
    double? weight,
    required String gender,
    required AppLanguage preferredLanguage,
    double audioSpeed = 0.75,
    String? medicalNotes,
  }) async {
    final db = await database;
    final existing = await getPatientByUserId(userId);
    final profileId = (existing?['profile_id'] as String?) ??
        'prof_${DateTime.now().microsecondsSinceEpoch}';
    final nowIso = DateTime.now().toIso8601String();

    if (existing == null) {
      await db.insert(tablePatients, {
        'profile_id': profileId,
        'user_id': userId,
        'name': name.trim(),
        'age': age,
        'weight': weight,
        'gender': gender.trim(),
        'preferred_language': preferredLanguage.code,
        'audio_speed': audioSpeed,
        'medical_notes': medicalNotes?.trim(),
        'updated_at': nowIso,
      });
    } else {
      await db.update(
        tablePatients,
        {
          'name': name.trim(),
          'age': age,
          'weight': weight,
          'gender': gender.trim(),
          'preferred_language': preferredLanguage.code,
          'audio_speed': audioSpeed,
          'medical_notes': medicalNotes?.trim(),
          'updated_at': nowIso,
        },
        where: 'profile_id = ?',
        whereArgs: [profileId],
      );
    }
    return profileId;
  }

  Future<void> updatePatientPreferences({
    required String profileId,
    AppLanguage? preferredLanguage,
    double? audioSpeed,
  }) async {
    final db = await database;
    final values = <String, Object?>{
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (preferredLanguage != null) {
      values['preferred_language'] = preferredLanguage.code;
    }
    if (audioSpeed != null) {
      values['audio_speed'] = audioSpeed;
    }
    await db.update(
      tablePatients,
      values,
      where: 'profile_id = ?',
      whereArgs: [profileId],
    );
  }

  // ==================== CONSENTS (`consents`) ====================

  Future<void> recordConsent({
    required String profileId,
    required String purpose,
    required bool granted,
  }) async {
    final db = await database;
    final consentId = 'cons_${DateTime.now().microsecondsSinceEpoch}';
    await db.insert(tableConsents, {
      'consent_id': consentId,
      'profile_id': profileId,
      'purpose': purpose,
      'granted': granted ? 1 : 0,
      'granted_at': DateTime.now().toIso8601String(),
    });
  }

  Future<bool> getLatestConsentGranted({
    required String profileId,
    required String purpose,
  }) async {
    final db = await database;
    final rows = await db.query(
      tableConsents,
      where: 'profile_id = ? AND purpose = ?',
      whereArgs: [profileId, purpose],
      orderBy: 'granted_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return false;
    return (rows.first['granted'] as int?) == 1;
  }

  Future<List<Map<String, Object?>>> getConsentsForProfile(
    String profileId,
  ) async {
    final db = await database;
    return db.query(
      tableConsents,
      where: 'profile_id = ?',
      whereArgs: [profileId],
      orderBy: 'granted_at DESC',
    );
  }

  // ==================== INTAKE RECORDS (`intake_records`) ====================

  Future<void> insertIntakeRecord({
    required String profileId,
    required PainConsultationRecord record,
    required String painSeverityLabel,
    required String recommendedCategory,
  }) async {
    final db = await database;
    await db.insert(
      tableIntakeRecords,
      {
        'intake_id': record.recordId,
        'profile_id': profileId,
        'pain_location': record.painAreaKey,
        'pain_severity': painSeverityLabel,
        'pain_score_before': record.painSeverity,
        'symptom_input': record.reportedText,
        'language_code': record.languageCode,
        'detected_condition_en': record.detectedConditionEn,
        'detected_condition_ur': record.detectedConditionUr,
        'recommended_category': recommendedCategory,
        'recommended_exercises_json': jsonEncode(record.recommendedExerciseIds),
        'created_at': record.createdAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<PainConsultationRecord>> getIntakeRecordsForProfile(
    String profileId,
  ) async {
    final db = await database;
    final rows = await db.query(
      tableIntakeRecords,
      where: 'profile_id = ?',
      whereArgs: [profileId],
      orderBy: 'created_at DESC',
    );

    return rows.map((row) {
      final rawJson = (row['recommended_exercises_json'] as String?) ?? '[]';
      final decodedIds = (jsonDecode(rawJson) as List<dynamic>).cast<String>();
      return PainConsultationRecord(
        recordId: row['intake_id'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
        languageCode: (row['language_code'] as String?) ?? 'en',
        reportedText: (row['symptom_input'] as String?) ?? '',
        detectedConditionEn: (row['detected_condition_en'] as String?) ?? '',
        detectedConditionUr: (row['detected_condition_ur'] as String?) ?? '',
        painAreaKey: (row['pain_location'] as String?) ?? 'general',
        painSeverity: (row['pain_score_before'] as int?) ?? 5,
        recommendedExerciseIds: decodedIds,
        painSeverityLabel: row['pain_severity'] as String?,
        recommendedCategory: row['recommended_category'] as String?,
      );
    }).toList(growable: false);
  }

  Future<void> deleteIntakeRecord(String intakeId) async {
    final db = await database;
    await db.delete(
      tableIntakeRecords,
      where: 'intake_id = ?',
      whereArgs: [intakeId],
    );
  }

  // ==================== EXERCISE SESSIONS (`exercise_sessions`) ====================

  Future<void> insertExerciseSession({
    required String profileId,
    required ExerciseCompletionRecord session,
    required String exerciseName,
    required String painLevel,
  }) async {
    final db = await database;
    await db.insert(
      tableExerciseSessions,
      {
        'session_id': session.completionId,
        'profile_id': profileId,
        'exercise_id': session.exerciseId,
        'exercise_name': exerciseName,
        'pain_level': painLevel,
        'status': session.status,
        'feedback': session.feedback.labelEn,
        'pain_score_before': session.prePainScore,
        'pain_score_after': session.postPainScore,
        'completed_at': session.completedAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ExerciseCompletionRecord>> getExerciseSessionsForProfile(
    String profileId,
  ) async {
    final db = await database;
    final rows = await db.query(
      tableExerciseSessions,
      where: 'profile_id = ?',
      whereArgs: [profileId],
      orderBy: 'completed_at DESC',
    );

    return rows.map((row) {
      return ExerciseCompletionRecord(
        completionId: row['session_id'] as String,
        exerciseId: row['exercise_id'] as String,
        completedAt: DateTime.parse(row['completed_at'] as String),
        prePainScore: (row['pain_score_before'] as int?) ?? 5,
        postPainScore: (row['pain_score_after'] as int?) ?? 5,
        feedback: PostExerciseFeedback.fromStored(row['feedback'] as String?),
        status: (row['status'] as String?) ?? 'completed',
        exerciseName: row['exercise_name'] as String?,
        painLevel: row['pain_level'] as String?,
      );
    }).toList(growable: false);
  }

  Future<void> deleteExerciseSession(String sessionId) async {
    final db = await database;
    await db.delete(
      tableExerciseSessions,
      where: 'session_id = ?',
      whereArgs: [sessionId],
    );
  }

  // ==================== AGGREGATE ACCOUNT LOADER ====================

  Future<PatientAccount?> loadAccountByUserId(String userId) async {
    final user = await getUserById(userId);
    if (user == null) return null;

    final patient = await getPatientByUserId(userId);
    if (patient == null) {
      return PatientAccount(
        userId: user['user_id'] as String,
        email: user['email'] as String,
        passwordHash: user['password_hash'] as String,
        createdAt: DateTime.parse(user['created_at'] as String),
      );
    }

    final profileId = patient['profile_id'] as String;
    final langCode = (patient['preferred_language'] as String?) ?? 'en';
    final lang = AppLanguage.values.firstWhere(
      (l) => l.code == langCode,
      orElse: () => AppLanguage.english,
    );

    final facialConsent = await getLatestConsentGranted(
      profileId: profileId,
      purpose: 'facial_analysis',
    );
    final intakeRecords = await getIntakeRecordsForProfile(profileId);
    final sessions = await getExerciseSessionsForProfile(profileId);

    return PatientAccount(
      userId: user['user_id'] as String,
      email: user['email'] as String,
      passwordHash: user['password_hash'] as String,
      createdAt: DateTime.parse(user['created_at'] as String),
      profileId: profileId,
      fullName: patient['name'] as String?,
      age: patient['age'] as int?,
      weightKg: (patient['weight'] as num?)?.toDouble(),
      gender: patient['gender'] as String?,
      preferredLanguage: lang,
      audioSpeedPreference:
          (patient['audio_speed'] as num?)?.toDouble() ?? 0.75,
      medicalNotes: patient['medical_notes'] as String?,
      facialConsentGranted: facialConsent,
      history: intakeRecords,
      completions: sessions,
    );
  }
}
