/// Movement phases per SRDS Section 6.3 and Appendix G.
enum RepetitionPhase {
  rest,
  descent,
  peak,
  returning,
  trackingLost,
}

/// Explicit finite-state machine for repetition counting (FR-15, TC-REP-01/02).
///
/// Partial movements, jitter, and tracking interruptions do not increment the
/// completed repetition count.
class RepetitionFsm {
  RepetitionFsm({
    required this.startThresholdDeg,
    required this.peakThresholdDeg,
    this.increasingToPeak = true,
  });

  final double startThresholdDeg;
  final double peakThresholdDeg;
  final bool increasingToPeak;

  RepetitionPhase _phase = RepetitionPhase.rest;
  int _completedReps = 0;
  double _sessionPeakRom = 0.0;

  RepetitionPhase get phase => _phase;
  int get completedReps => _completedReps;
  double get sessionPeakRom => _sessionPeakRom;

  /// Updates the FSM with the latest valid joint angle.
  /// Returns `true` if a full, valid repetition was committed on this update.
  bool update(double? angleDeg) {
    if (angleDeg == null) {
      _phase = RepetitionPhase.trackingLost;
      return false;
    }

    if (angleDeg > _sessionPeakRom) {
      _sessionPeakRom = angleDeg;
    }

    switch (_phase) {
      case RepetitionPhase.trackingLost:
        // Require returning to rest posture before counting resumes (FR-18).
        if (_isInRestRegion(angleDeg)) {
          _phase = RepetitionPhase.rest;
        }
        return false;

      case RepetitionPhase.rest:
        if (_hasEnteredActiveRegion(angleDeg)) {
          _phase = RepetitionPhase.descent;
        }
        return false;

      case RepetitionPhase.descent:
        if (_hasReachedPeak(angleDeg)) {
          _phase = RepetitionPhase.peak;
        } else if (_isInRestRegion(angleDeg)) {
          // Partial movement aborted before peak -> reset without counting.
          _phase = RepetitionPhase.rest;
        }
        return false;

      case RepetitionPhase.peak:
        if (!_hasReachedPeak(angleDeg)) {
          _phase = RepetitionPhase.returning;
        }
        return false;

      case RepetitionPhase.returning:
        if (_isInRestRegion(angleDeg)) {
          _completedReps += 1;
          _phase = RepetitionPhase.rest;
          return true;
        }
        return false;
    }
  }

  void resetForPause() {
    _phase = RepetitionPhase.trackingLost;
  }

  bool _isInRestRegion(double angle) {
    return increasingToPeak
        ? angle <= startThresholdDeg
        : angle >= startThresholdDeg;
  }

  bool _hasEnteredActiveRegion(double angle) {
    return increasingToPeak
        ? angle > startThresholdDeg
        : angle < startThresholdDeg;
  }

  bool _hasReachedPeak(double angle) {
    return increasingToPeak
        ? angle >= peakThresholdDeg
        : angle <= peakThresholdDeg;
  }
}
