import '../../domain/models/consent_record.dart';
import '../../domain/models/patient_profile.dart';
import '../../domain/models/session_record.dart';

/// Persistence contract (SRDS Section 12 & 17.3; SQLite or Hive candidate, OD-05).
abstract class SessionRepository {
  Future<PatientProfile?> loadProfile(String profileId);
  Future<void> saveProfile(PatientProfile profile);

  Future<List<SessionRecord>> listSessions(String profileId);
  Future<void> saveSession(SessionRecord session);

  Future<List<ConsentRecord>> listConsents(String profileId);
  Future<void> saveConsent(ConsentRecord consent);
}

/// In-memory development stub to allow offline UI & unit testing before
/// SQLite/Hive schema and encryption (OD-05/OD-06) are finalized.
class InMemorySessionRepository implements SessionRepository {
  final Map<String, PatientProfile> _profiles = {};
  final List<SessionRecord> _sessions = [];
  final List<ConsentRecord> _consents = [];

  @override
  Future<PatientProfile?> loadProfile(String profileId) async =>
      _profiles[profileId];

  @override
  Future<void> saveProfile(PatientProfile profile) async {
    _profiles[profile.profileId] = profile;
  }

  @override
  Future<List<SessionRecord>> listSessions(String profileId) async {
    return _sessions
        .where((s) => s.profileId == profileId)
        .toList(growable: false);
  }

  @override
  Future<void> saveSession(SessionRecord session) async {
    _sessions.add(session);
  }

  @override
  Future<List<ConsentRecord>> listConsents(String profileId) async {
    return _consents
        .where((c) => c.profileId == profileId)
        .toList(growable: false);
  }

  @override
  Future<void> saveConsent(ConsentRecord consent) async {
    _consents.add(consent);
  }
}
