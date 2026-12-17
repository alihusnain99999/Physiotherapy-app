/// Explicit session lifecycle outcomes (SRDS Section 9.1, 12.3).
enum SessionStatus {
  completed,
  stoppedEarly,
  interrupted,
  discarded,
}

/// Proposal-defined non-diagnostic facial pain-cue tiers (SRDS Appendix H).
enum PainCueTier {
  unavailable,
  noPain,
  mild,
  moderate,
  severe,
}

/// REP_EVENT entity (SRDS Section 12.1).
class RepetitionEvent {
  const RepetitionEvent({
    required this.repId,
    required this.sessionId,
    required this.timestamp,
    required this.peakAngleDeg,
    required this.withinCorridor,
    this.formNote,
  });

  final String repId;
  final String sessionId;
  final DateTime timestamp;
  final double peakAngleDeg;
  final bool withinCorridor;
  final String? formNote;
}

/// PAIN_EVENT entity (SRDS Section 12.1, FR-23).
/// Stores event metadata only; raw video is never persisted by default.
class PainEvent {
  const PainEvent({
    required this.eventId,
    required this.sessionId,
    required this.timestamp,
    required this.tier,
    required this.duration,
  });

  final String eventId;
  final String sessionId;
  final DateTime timestamp;
  final PainCueTier tier;
  final Duration duration;
}

/// SESSION entity (SRDS Section 9.1, 12.1).
class SessionRecord {
  const SessionRecord({
    required this.sessionId,
    required this.profileId,
    required this.exerciseId,
    required this.exerciseRulesVersion,
    required this.startedAt,
    required this.endedAt,
    required this.status,
    required this.completedRepetitions,
    required this.peakRomDeg,
    required this.formAccuracyPercent,
    required this.repEvents,
    required this.painEvents,
    this.lowConfidenceSession = false,
  });

  final String sessionId;
  final String profileId;
  final String exerciseId;
  final String exerciseRulesVersion;
  final DateTime startedAt;
  final DateTime endedAt;
  final SessionStatus status;
  final int completedRepetitions;
  final double peakRomDeg;
  final double formAccuracyPercent;
  final List<RepetitionEvent> repEvents;
  final List<PainEvent> painEvents;
  final bool lowConfidenceSession;
}
