import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_language.dart';
import '../../domain/models/patient_account.dart';
import '../../services/platform/android_native_bridge.dart';
import '../../services/recommendation/pain_exercise_recommender.dart';
import '../../services/storage/local_account_store.dart';
import 'exercise_demo_screen.dart';
import 'onboarding_screen.dart';

/// Displays the patient profile, daily exercise progress bar, before/after pain
/// completion history, and saved pain condition records (Features #3, #8 & Upgrade #4).
class ProfileHistoryScreen extends StatelessWidget {
  const ProfileHistoryScreen({
    super.key,
    required this.store,
    required this.account,
    required this.onAccountUpdated,
    required this.onLoggedOut,
    this.bridge = const AndroidNativeBridge(),
  });

  final LocalAccountStore store;
  final PatientAccount account;
  final ValueChanged<PatientAccount> onAccountUpdated;
  final VoidCallback onLoggedOut;
  final AndroidNativeBridge bridge;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PatientAccount?>(
      valueListenable: store.accountListenable,
      builder: (context, liveAccount, _) {
        return _buildBody(context, liveAccount ?? account);
      },
    );
  }

  Widget _buildBody(BuildContext context, PatientAccount account) {
    final lang = account.preferredLanguage == AppLanguage.urdu
        ? AppLanguage.urdu
        : AppLanguage.english;
    final isUrdu = lang == AppLanguage.urdu;
    final scheme = Theme.of(context).colorScheme;
    final completedTodayCount = account.completedExerciseIdsToday().length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Patient Profile Summary Card
        Card(
          color: scheme.primaryContainer.withValues(alpha: 0.55),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.onPrimary,
                      child: Text(
                        (account.fullName?.isNotEmpty == true
                                ? account.fullName![0]
                                : account.email[0])
                            .toUpperCase(),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            account.fullName ?? 'Patient',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(account.email),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.cake_outlined, size: 16),
                      label: Text(
                        isUrdu
                            ? 'عمر: ${account.age ?? '-'} سال'
                            : 'Age: ${account.age ?? '-'} yrs',
                      ),
                    ),
                    Chip(
                      avatar: const Icon(Icons.person_outline, size: 16),
                      label: Text(account.gender ?? '-'),
                    ),
                    Chip(
                      avatar: const Icon(Icons.check_circle_outline, size: 16),
                      label: Text(
                        isUrdu
                            ? 'آج مکمل: $completedTodayCount'
                            : 'Done today: $completedTodayCount',
                      ),
                    ),
                  ],
                ),
                if (account.medicalNotes != null &&
                    account.medicalNotes!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    '${isUrdu ? 'طبی نوٹس:' : 'Medical Notes:'} ${account.medicalNotes}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => OnboardingScreen(
                              store: store,
                              account: account,
                              onProfileCreated: (updated) {
                                onAccountUpdated(updated);
                                Navigator.of(context).pop();
                              },
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(isUrdu ? 'ترمیم کریں' : 'Edit Profile'),
                    ),
                    const SizedBox(width: 10),
                    TextButton.icon(
                      onPressed: () async {
                        await store.logout();
                        onLoggedOut();
                      },
                      icon: const Icon(Icons.logout),
                      label: Text(isUrdu ? 'لاگ آؤٹ' : 'Log Out'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Completed Exercises & Before/After Pain Progress (Upgrade #4)
        const SizedBox(height: 20),
        Text(
          isUrdu
              ? 'مکمل شدہ ورزشیں اور درد کی پیش رفت (${account.completions.length})'
              : 'Completed Exercises & Pain Progress (${account.completions.length})',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (account.completions.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                isUrdu
                    ? 'کسی بھی ورزش کی اسکرین پر "ورزش مکمل نشان زد کریں" دبانے پر آپ کا پہلے اور بعد کا درد یہاں محفوظ ہو جائے گا۔'
                    : 'Tap "Mark as Completed" inside any exercise to log your before/after pain score and progress here.',
              ),
            ),
          )
        else
          ...account.completions.take(10).map((comp) {
            final ex = PainExerciseRecommender.findById(comp.exerciseId);
            final improved = comp.postPainScore < comp.prePainScore;
            final worsened = comp.postPainScore > comp.prePainScore;
            final dateStr =
                '${comp.completedAt.year}-${comp.completedAt.month.toString().padLeft(2, '0')}-${comp.completedAt.day.toString().padLeft(2, '0')} '
                '${comp.completedAt.hour.toString().padLeft(2, '0')}:${comp.completedAt.minute.toString().padLeft(2, '0')}';

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: comp.feedback == PostExerciseFeedback.painful
                      ? scheme.errorContainer
                      : Colors.green.shade100,
                  child: Icon(
                    comp.feedback == PostExerciseFeedback.painful
                        ? Icons.warning_amber
                        : Icons.check,
                    color: comp.feedback == PostExerciseFeedback.painful
                        ? scheme.onErrorContainer
                        : Colors.green.shade800,
                  ),
                ),
                title: Text(
                  ex?.name(lang) ?? comp.exerciseId,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '$dateStr • ${comp.feedback.label(lang)}',
                ),
                trailing: Chip(
                  visualDensity: VisualDensity.compact,
                  backgroundColor: improved
                      ? Colors.green.shade100
                      : worsened
                          ? scheme.errorContainer
                          : scheme.secondaryContainer,
                  label: Text(
                    '${comp.prePainScore} → ${comp.postPainScore}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            );
          }),

        // Saved Pain Reports & Recommended Exercises (Feature #8)
        const SizedBox(height: 20),
        Text(
          isUrdu
              ? 'محفوظ شدہ درد اور تجویز کردہ ورزشیں (${account.history.length})'
              : 'Saved Conditions & Recommended Exercises (${account.history.length})',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (account.history.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                isUrdu
                    ? 'ابھی کوئی ریکارڈ موجود نہیں۔ درد کی تفصیل درج کریں تو آپ کی حالت اور تجویز کردہ ورزشیں یہاں محفوظ ہو جائیں گی۔'
                    : 'No records yet. Submit a pain report in the Pain Input tab and your condition and recommended exercises will be saved here automatically.',
              ),
            ),
          )
        else
          ...account.history.map((record) {
            final dateStr =
                '${record.createdAt.year}-${record.createdAt.month.toString().padLeft(2, '0')}-${record.createdAt.day.toString().padLeft(2, '0')} '
                '${record.createdAt.hour.toString().padLeft(2, '0')}:${record.createdAt.minute.toString().padLeft(2, '0')}';

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            record.conditionLabel(lang),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text('${record.painSeverity}/10'),
                        ),
                      ],
                    ),
                    Text(
                      dateStr,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '"${record.reportedText}"',
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: record.recommendedExerciseIds.map((id) {
                        final ex = PainExerciseRecommender.findById(id);
                        if (ex == null) return const SizedBox.shrink();
                        final done = account.isCompletedToday(id);
                        return ActionChip(
                          avatar: Icon(
                            done ? Icons.check_circle : Icons.play_arrow,
                            size: 16,
                            color: done ? Colors.green.shade700 : null,
                          ),
                          label: Text(ex.name(lang)),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ExerciseDemoScreen(
                                  exercise: ex,
                                  initialLanguage: lang,
                                  store: store,
                                  account: account,
                                  onAccountUpdated: onAccountUpdated,
                                  initialPainScore: record.painSeverity,
                                  bridge: bridge,
                                ),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
