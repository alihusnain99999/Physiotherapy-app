import '../../core/localization/app_language.dart';

enum WellnessRuleStatus { draft, reviewed, active, withdrawn }

/// WELLNESS_RULE entity (SRDS Section 9.4-9.6, Appendix L).
class WellnessRule {
  const WellnessRule({
    required this.ruleId,
    required this.version,
    required this.language,
    required this.topic,
    required this.content,
    required this.disclaimer,
    required this.status,
    this.painSiteCondition,
  });

  final String ruleId;
  final String version;
  final AppLanguage language;
  final String topic;
  final String content;
  final String disclaimer;
  final WellnessRuleStatus status;
  final String? painSiteCondition;
}
