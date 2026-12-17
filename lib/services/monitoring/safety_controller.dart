import '../../core/constants/srds_defaults.dart';
import '../../domain/models/session_record.dart';

/// Safety controller enforcing SRDS Section 7.2, 7.3, and Appendix I:
/// - Manual pause/stop always takes precedence (FR-21).
/// - Severe facial cue sustained > 2.0s triggers a safety pause (FR-20).
/// - No automatic restart; resume requires explicit patient action (FR-22).
class SafetyController {
  SafetyController({
    this.severeCueThreshold = SrdsDefaults.severeCuePauseThreshold,
  });

  final Duration severeCueThreshold;

  DateTime? _severeCueStartedAt;
  bool _isSafetyPaused = false;
  bool _isUserPaused = false;

  bool get isSafetyPaused => _isSafetyPaused;
  bool get isUserPaused => _isUserPaused;
  bool get isPaused => _isSafetyPaused || _isUserPaused;

  /// Evaluates an optional, consented facial cue tier at [timestamp].
  /// Returns `true` if this observation triggered a new safety pause.
  bool evaluateFacialCue({
    required PainCueTier tier,
    required DateTime timestamp,
    required bool facialAnalysisConsented,
  }) {
    if (!facialAnalysisConsented || _isSafetyPaused || _isUserPaused) {
      _severeCueStartedAt = null;
      return false;
    }

    if (tier == PainCueTier.severe) {
      _severeCueStartedAt ??= timestamp;
      final elapsed = timestamp.difference(_severeCueStartedAt!);
      if (elapsed > severeCueThreshold) {
        _isSafetyPaused = true;
        return true;
      }
    } else {
      _severeCueStartedAt = null;
    }

    return false;
  }

  void triggerManualPause() {
    _isUserPaused = true;
    _severeCueStartedAt = null;
  }

  /// Explicit patient action required to resume (FR-22).
  void confirmExplicitResume() {
    _isSafetyPaused = false;
    _isUserPaused = false;
    _severeCueStartedAt = null;
  }
}
