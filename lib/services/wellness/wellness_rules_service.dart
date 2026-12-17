import '../../core/constants/srds_defaults.dart';
import '../../core/localization/app_language.dart';
import '../../domain/models/wellness_rule.dart';

/// Curated, rule-based wellness service (SRDS Section 9.4-9.6, Appendix L).
///
/// Only active, reviewed rules are returned; when no rule matches, returns a
/// neutral safety message rather than inventing advice.
class WellnessRulesService {
  WellnessRulesService(this._rules);

  final List<WellnessRule> _rules;

  List<WellnessRule> selectApprovedGuidance({
    required AppLanguage language,
    String? painSite,
  }) {
    final matching = _rules.where((rule) {
      if (rule.status != WellnessRuleStatus.active) return false;
      if (rule.language != language) return false;
      if (rule.painSiteCondition != null &&
          rule.painSiteCondition != painSite) {
        return false;
      }
      return true;
    }).toList(growable: false);

    if (matching.isNotEmpty) {
      return matching;
    }

    return [
      WellnessRule(
        ruleId: 'SAFE_FALLBACK_001',
        version: SrdsDefaults.clinicalRulesVersion,
        language: language,
        topic: 'General Safety Guidance',
        content:
            'Maintain comfortable posture, pace activity gradually, and consult '
            'a qualified physiotherapist or physician for personalized advice.',
        disclaimer: SrdsDefaults.nonDiagnosticDisclaimer,
        status: WellnessRuleStatus.active,
      ),
    ];
  }
}
