/// Supported application languages (SRDS Section 8.1, FR-24).
enum AppLanguage {
  english('en', 'English'),
  urdu('ur', 'اردو'),
  punjabi('pa', 'پنجابی');

  const AppLanguage(this.code, this.displayName);

  final String code;
  final String displayName;
}

/// Stable cross-language prompt definition (SRDS Section 8.3, Appendix J).
class LocalizedPrompt {
  const LocalizedPrompt({
    required this.promptId,
    required this.isSafetyCritical,
    required this.textByLanguage,
    required this.audioAssetByLanguage,
  });

  final String promptId;
  final bool isSafetyCritical;
  final Map<AppLanguage, String> textByLanguage;
  final Map<AppLanguage, String> audioAssetByLanguage;

  String textFor(AppLanguage language) {
    return textByLanguage[language] ??
        textByLanguage[AppLanguage.english] ??
        promptId;
  }

  String? audioAssetFor(AppLanguage language) => audioAssetByLanguage[language];
}
