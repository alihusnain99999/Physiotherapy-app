import '../../core/constants/srds_defaults.dart';
import '../../domain/models/patient_profile.dart';
import '../../domain/models/recommendation_result.dart';

/// Replaceable adapter for on-device ML inference (TFLite candidate, Sec 17.3).
abstract class ModelAdapter {
  String get modelVersion;
  String get schemaVersion;

  Future<RecommendationResult> predict(PatientProfile profile);
}

/// Safe fallback adapter used until the benchmarked TFLite model (Appendix E)
/// is trained, validated, and packaged into `assets/models/`.
class UnconfiguredModelAdapter implements ModelAdapter {
  @override
  String get modelVersion => 'unconfigured-0.0.0';

  @override
  String get schemaVersion => SrdsDefaults.intakeSchemaVersion;

  @override
  Future<RecommendationResult> predict(PatientProfile profile) async {
    return RecommendationResult(
      recordId: 'rec_${DateTime.now().millisecondsSinceEpoch}',
      profileId: profile.profileId,
      modelVersion: modelVersion,
      schemaVersion: schemaVersion,
      status: RecommendationStatus.noResultRuntimeError,
      limitationsNotice: SrdsDefaults.nonDiagnosticDisclaimer,
      reason:
          'On-device ML model artifact is not yet packaged. Please consult a '
          'qualified physiotherapist or select a clinician-approved exercise.',
    );
  }
}

/// Validates intake inputs before invoking [ModelAdapter] (FR-03 to FR-10).
class RecommendationService {
  RecommendationService(this._modelAdapter);

  final ModelAdapter _modelAdapter;

  Future<RecommendationResult> recommend(PatientProfile profile) async {
    final missingFields = <String>[];
    if (profile.painSite == null || profile.painSite!.trim().isEmpty) {
      missingFields.add('painSite');
    }
    if (profile.reportedPainSeverity == null) {
      missingFields.add('reportedPainSeverity');
    }
    if (profile.ageYears == null || profile.ageYears! <= 0) {
      missingFields.add('ageYears');
    }
    if (profile.weightKg == null || profile.weightKg! <= 0) {
      missingFields.add('weightKg');
    }

    if (missingFields.isNotEmpty) {
      return RecommendationResult(
        recordId: 'rec_${DateTime.now().millisecondsSinceEpoch}',
        profileId: profile.profileId,
        modelVersion: _modelAdapter.modelVersion,
        schemaVersion: _modelAdapter.schemaVersion,
        status: RecommendationStatus.noResultInvalidInput,
        limitationsNotice: SrdsDefaults.nonDiagnosticDisclaimer,
        reason: 'Missing or invalid required intake fields: '
            '${missingFields.join(', ')}.',
      );
    }

    return _modelAdapter.predict(profile);
  }
}
