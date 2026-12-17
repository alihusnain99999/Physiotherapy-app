import '../../core/constants/srds_defaults.dart';
import '../../core/localization/app_language.dart';

/// Asynchronous trilingual prompt controller with debounce (SRDS Section 8, App J).
///
/// Safety-critical prompts pre-empt routine prompts; equivalent routine prompts
/// respect the proposed 3.5-second cooldown (FR-26, TC-AUD-01).
class VoiceFeedbackService {
  VoiceFeedbackService({
    this.cooldown = SrdsDefaults.promptDebounceCooldown,
  });

  final Duration cooldown;
  final Map<String, DateTime> _lastPlayedAt = {};
  bool _muteNonCritical = false;

  bool get muteNonCritical => _muteNonCritical;

  void setMuteNonCritical(bool muted) {
    _muteNonCritical = muted;
  }

  /// Decides whether a prompt should be emitted now and returns the visible
  /// text equivalent (FR-27, FR-28). Audio asset playback will be wired to an
  /// async WAV player without blocking camera analysis (FR-25).
  String? dispatchPrompt({
    required LocalizedPrompt prompt,
    required AppLanguage language,
    required DateTime now,
  }) {
    if (!prompt.isSafetyCritical) {
      final last = _lastPlayedAt[prompt.promptId];
      if (last != null && now.difference(last) < cooldown) {
        return null;
      }
    }

    _lastPlayedAt[prompt.promptId] = now;
    // TODO: Play prompt.audioAssetFor(language) asynchronously when not muted,
    // falling back safely to visible text if the WAV asset is unavailable.
    return prompt.textFor(language);
  }
}
