/// Distinct consent purposes required by SRDS Section 15.2 & NFR-S06.
enum ConsentPurpose {
  facialAnalysis,
  telehealthDataTransfer,
  progressReportSharing,
}

/// CONSENT entity (SRDS Section 12.1, 12.3).
class ConsentRecord {
  const ConsentRecord({
    required this.consentId,
    required this.profileId,
    required this.purpose,
    required this.noticeVersion,
    required this.granted,
    required this.recordedAt,
    this.revokedAt,
  });

  final String consentId;
  final String profileId;
  final ConsentPurpose purpose;
  final String noticeVersion;
  final bool granted;
  final DateTime recordedAt;
  final DateTime? revokedAt;
}
