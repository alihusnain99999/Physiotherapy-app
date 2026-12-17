import 'package:flutter/foundation.dart';

import '../../core/localization/app_language.dart';
import '../../domain/models/guided_exercise.dart';
import '../../domain/models/patient_account.dart';
import '../auth/password_hasher.dart';
import '../recommendation/pain_exercise_recommender.dart';
import 'database_helper.dart';

class AuthResult {
  const AuthResult({required this.success, this.account, this.errorMessage});

  final bool success;
  final PatientAccount? account;
  final String? errorMessage;
}

/// High-level account & persistence facade backed 100% by SQLite
/// ([DatabaseHelper], `physio_assistant.db`).
class LocalAccountStore {
  LocalAccountStore({DatabaseHelper? databaseHelper})
      : dbHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper dbHelper;
  final ValueNotifier<PatientAccount?> _accountNotifier =
      ValueNotifier<PatientAccount?>(null);

  bool _initialized = false;

  ValueListenable<PatientAccount?> get accountListenable => _accountNotifier;

  PatientAccount? get currentAccount => _accountNotifier.value;

  Future<void> initialize() async {
    if (_initialized) return;
    await dbHelper.init();
    final activeUserId = await dbHelper.getActiveUserId();
    if (activeUserId != null) {
      _accountNotifier.value = await dbHelper.loadAccountByUserId(activeUserId);
    }
    _initialized = true;
  }

  Future<PatientAccount?> reloadCurrentAccount() async {
    await initialize();
    final activeUserId = await dbHelper.getActiveUserId();
    if (activeUserId == null) {
      _accountNotifier.value = null;
      return null;
    }
    final loaded = await dbHelper.loadAccountByUserId(activeUserId);
    _accountNotifier.value = loaded;
    return loaded;
  }

  Future<AuthResult> signUp({
    required String email,
    required String password,
  }) async {
    await initialize();
    final normalizedEmail = email.trim().toLowerCase();

    if (!_isValidEmail(normalizedEmail)) {
      return const AuthResult(
        success: false,
        errorMessage: 'Please enter a valid email address.',
      );
    }
    if (password.length < 6) {
      return const AuthResult(
        success: false,
        errorMessage: 'Password must be at least 6 characters long.',
      );
    }
    if (await dbHelper.findUserByEmail(normalizedEmail) != null) {
      return const AuthResult(
        success: false,
        errorMessage:
            'An account with this email already exists. Please log in.',
      );
    }

    final userId = 'usr_${DateTime.now().microsecondsSinceEpoch}';
    final storedHash = PasswordHasher.createSaltedHash(password);

    await dbHelper.insertUser(
      userId: userId,
      email: normalizedEmail,
      passwordHash: storedHash,
      createdAt: DateTime.now(),
    );
    await dbHelper.setActiveUserId(userId);

    final account = await dbHelper.loadAccountByUserId(userId);
    _accountNotifier.value = account;
    return AuthResult(success: true, account: account);
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    await initialize();
    final normalizedEmail = email.trim().toLowerCase();
    final user = await dbHelper.findUserByEmail(normalizedEmail);

    if (user == null) {
      return const AuthResult(
        success: false,
        errorMessage: 'No account found for this email. Please sign up first.',
      );
    }

    final valid = PasswordHasher.verifySaltedHash(
      password: password,
      storedHash: user['password_hash'] as String,
    );
    if (!valid) {
      return const AuthResult(
        success: false,
        errorMessage: 'Incorrect password. Please try again.',
      );
    }

    final userId = user['user_id'] as String;
    await dbHelper.setActiveUserId(userId);
    final account = await dbHelper.loadAccountByUserId(userId);
    _accountNotifier.value = account;
    return AuthResult(success: true, account: account);
  }

  Future<void> logout() async {
    await initialize();
    await dbHelper.setActiveUserId(null);
    _accountNotifier.value = null;
  }

  Future<PatientAccount> savePatientProfile({
    required String fullName,
    required int age,
    double? weightKg,
    required String gender,
    required AppLanguage preferredLanguage,
    String? medicalNotes,
    bool? facialConsentGranted,
    double? audioSpeedPreference,
  }) async {
    await initialize();
    final activeUserId = await dbHelper.getActiveUserId();
    if (activeUserId == null) {
      throw StateError('Cannot save profile without an active user session.');
    }

    final existing = await dbHelper.getPatientByUserId(activeUserId);
    final speed = audioSpeedPreference ??
        (existing?['audio_speed'] as num?)?.toDouble() ??
        0.75;

    final profileId = await dbHelper.upsertPatientProfile(
      userId: activeUserId,
      name: fullName,
      age: age,
      weight: weightKg ?? (existing?['weight'] as num?)?.toDouble(),
      gender: gender,
      preferredLanguage: preferredLanguage,
      audioSpeed: speed,
      medicalNotes: medicalNotes,
    );

    if (facialConsentGranted != null) {
      await dbHelper.recordConsent(
        profileId: profileId,
        purpose: 'facial_analysis',
        granted: facialConsentGranted,
      );
    }

    final updated = (await dbHelper.loadAccountByUserId(activeUserId))!;
    _accountNotifier.value = updated;
    return updated;
  }

  Future<PatientAccount> addConsultationRecord(
    PainConsultationRecord record,
  ) async {
    await initialize();
    final active = await reloadCurrentAccount();
    if (active == null || active.profileId == null) {
      throw StateError('Cannot record intake without an active patient profile.');
    }

    final tier = PainSeverityTier.fromScore(record.painSeverity);
    final severityName = tier == PainSeverityTier.severe
        ? 'Severe'
        : tier == PainSeverityTier.moderate
            ? 'Moderate'
            : 'Mild';

    await dbHelper.insertIntakeRecord(
      profileId: active.profileId!,
      record: record,
      painSeverityLabel: record.painSeverityLabel ?? severityName,
      recommendedCategory: record.recommendedCategory ?? tier.categoryEn,
    );

    final updated = (await dbHelper.loadAccountByUserId(active.userId))!;
    _accountNotifier.value = updated;
    return updated;
  }

  Future<PatientAccount> addExerciseCompletion(
    ExerciseCompletionRecord completion,
  ) async {
    await initialize();
    final active = await reloadCurrentAccount();
    if (active == null || active.profileId == null) {
      throw StateError(
        'Cannot record exercise session without an active patient profile.',
      );
    }

    final ex = PainExerciseRecommender.findById(completion.exerciseId);
    await dbHelper.insertExerciseSession(
      profileId: active.profileId!,
      session: completion,
      exerciseName: completion.exerciseName ?? ex?.nameEn ?? completion.exerciseId,
      painLevel: completion.painLevel ??
          ex?.targetSeverityTier.labelEn ??
          PainSeverityTier.fromScore(completion.prePainScore).labelEn,
    );

    final updated = (await dbHelper.loadAccountByUserId(active.userId))!;
    _accountNotifier.value = updated;
    return updated;
  }

  Future<PatientAccount> updatePreferredLanguage(AppLanguage language) async {
    await initialize();
    final active = await reloadCurrentAccount();
    if (active == null || active.profileId == null) {
      throw StateError('No active patient profile.');
    }
    await dbHelper.updatePatientPreferences(
      profileId: active.profileId!,
      preferredLanguage: language,
    );
    final updated = (await dbHelper.loadAccountByUserId(active.userId))!;
    _accountNotifier.value = updated;
    return updated;
  }

  Future<PatientAccount> updateAudioSpeedPreference(double speed) async {
    await initialize();
    final active = await reloadCurrentAccount();
    if (active == null || active.profileId == null) {
      throw StateError('No active patient profile.');
    }
    await dbHelper.updatePatientPreferences(
      profileId: active.profileId!,
      audioSpeed: speed,
    );
    final updated = (await dbHelper.loadAccountByUserId(active.userId))!;
    _accountNotifier.value = updated;
    return updated;
  }

  static bool _isValidEmail(String email) {
    return email.contains('@') && email.contains('.') && email.length >= 5;
  }
}
