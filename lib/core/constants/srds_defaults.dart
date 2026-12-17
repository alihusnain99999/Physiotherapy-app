/// Proposed timing, safety, and governance defaults from the SRDS.
///
/// Numerical values here are proposal-level parameters (SRDS Section 19.5) and
/// must be verified and clinically approved (OD-01, OD-10) before patient use.
class SrdsDefaults {
  const SrdsDefaults._();

  static const String appVersion = '1.0.0+1';
  static const String intakeSchemaVersion = '0.1.0-draft';
  static const String clinicalRulesVersion = '0.1.0-draft';

  /// Proposed severe facial pain-cue persistence threshold (FR-20, NFR-P03).
  static const Duration severeCuePauseThreshold = Duration(milliseconds: 2000);

  /// Proposed cooldown between equivalent audio prompts (FR-26, NFR-P04).
  static const Duration promptDebounceCooldown = Duration(milliseconds: 3500);

  /// Minimum landmark confidence before suppressing angle corrections (FR-17).
  static const double minLandmarkConfidence = 0.6;

  static const String nonDiagnosticDisclaimer =
      'This application is assistive and non-diagnostic. It does not diagnose '
      'conditions, prescribe treatment, replace a qualified physiotherapist, '
      'or provide emergency care. Stop immediately if discomfort worsens.';
}
