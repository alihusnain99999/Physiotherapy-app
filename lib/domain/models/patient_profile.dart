import '../../core/localization/app_language.dart';

/// PATIENT entity and structured intake values (SRDS Section 4, 12.1, App D).
///
/// Omitted optional values remain `null` — the system must never silently
/// substitute clinical defaults (FR-03, Section 4.2).
class PatientProfile {
  const PatientProfile({
    required this.profileId,
    required this.preferredLanguage,
    this.ageYears,
    this.weightKg,
    this.biologicalSex,
    this.painSite,
    this.reportedPainSeverity,
    this.priorConditionHistory,
  });

  final String profileId;
  final AppLanguage preferredLanguage;
  final int? ageYears;
  final double? weightKg;
  final String? biologicalSex;
  final String? painSite;
  final int? reportedPainSeverity; // e.g., 0-10 scale once clinically confirmed
  final String? priorConditionHistory;

  PatientProfile copyWith({
    AppLanguage? preferredLanguage,
    int? ageYears,
    double? weightKg,
    String? biologicalSex,
    String? painSite,
    int? reportedPainSeverity,
    String? priorConditionHistory,
  }) {
    return PatientProfile(
      profileId: profileId,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      ageYears: ageYears ?? this.ageYears,
      weightKg: weightKg ?? this.weightKg,
      biologicalSex: biologicalSex ?? this.biologicalSex,
      painSite: painSite ?? this.painSite,
      reportedPainSeverity: reportedPainSeverity ?? this.reportedPainSeverity,
      priorConditionHistory:
          priorConditionHistory ?? this.priorConditionHistory,
    );
  }
}
