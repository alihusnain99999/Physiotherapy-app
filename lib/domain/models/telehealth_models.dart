/// Booking states per SRDS Section 10, FR-41, and Appendix M.
enum BookingStatus { draft, pending, confirmed, failed, cancelled }

/// PROVIDER entity (SRDS Section 12.1, FR-39).
class ProviderProfile {
  const ProviderProfile({
    required this.providerId,
    required this.name,
    required this.specialty,
    required this.languages,
    required this.credentialVerified,
    required this.availableSlots,
  });

  final String providerId;
  final String name;
  final String specialty;
  final List<String> languages;
  final bool credentialVerified;
  final List<DateTime> availableSlots;
}

/// BOOKING entity (SRDS Section 12.1, FR-40 to FR-42).
class BookingRecord {
  const BookingRecord({
    required this.bookingId,
    required this.profileId,
    required this.providerId,
    required this.slot,
    required this.status,
    required this.reportSharingConsented,
  });

  final String bookingId;
  final String profileId;
  final String providerId;
  final DateTime slot;
  final BookingStatus status;
  final bool reportSharingConsented;
}
