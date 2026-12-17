import '../../domain/models/telehealth_models.dart';

/// Replaceable cloud booking & provider directory adapter (Firebase candidate,
/// SRDS Section 3.1, 10, 17.3, OD-05).
abstract class BookingService {
  Future<List<ProviderProfile>> searchProviders({
    String? specialty,
    String? language,
  });

  Future<BookingRecord> requestBooking({
    required String profileId,
    required String providerId,
    required DateTime slot,
    required bool reportSharingConsented,
    required String idempotencyKey,
  });
}

/// Replaceable WebRTC video consultation adapter (Agora/Jitsi candidate,
/// SRDS Section 10.2, 17.3, OD-05).
abstract class VideoCallAdapter {
  Future<void> joinConfirmedConsultation({
    required BookingRecord booking,
  });

  Future<void> leaveConsultation();
}
