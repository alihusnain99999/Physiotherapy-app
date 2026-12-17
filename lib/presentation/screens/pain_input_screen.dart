import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_language.dart';
import '../../domain/models/guided_exercise.dart';
import '../../domain/models/patient_account.dart';
import '../../services/platform/android_native_bridge.dart';
import '../../services/recommendation/pain_exercise_recommender.dart';
import '../../services/storage/local_account_store.dart';
import '../widgets/interactive_body_map.dart';
import '../widgets/safety_alert_dialog.dart';
import 'exercise_demo_screen.dart';

/// Bilingual (English / Urdu) pain input via Interactive Body Map, Text, or
/// Voice-to-Text, with live severity-adaptive recommendations (Bug #2 Fix).
class PainInputScreen extends StatefulWidget {
  const PainInputScreen({
    super.key,
    required this.store,
    required this.account,
    required this.onAccountUpdated,
    this.bridge = const AndroidNativeBridge(),
  });

  final LocalAccountStore store;
  final PatientAccount account;
  final ValueChanged<PatientAccount> onAccountUpdated;
  final AndroidNativeBridge bridge;

  @override
  State<PainInputScreen> createState() => _PainInputScreenState();
}

class _PainInputScreenState extends State<PainInputScreen> {
  final _painTextController = TextEditingController();
  late AppLanguage _language;

  String? _selectedAreaKey;
  int _severity = 5;
  bool _listening = false;
  PainAnalysisResult? _latestResult;

  @override
  void initState() {
    super.initState();
    _language = widget.account.preferredLanguage == AppLanguage.urdu
        ? AppLanguage.urdu
        : AppLanguage.english;
  }

  @override
  void didUpdateWidget(covariant PainInputScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextLang = widget.account.preferredLanguage == AppLanguage.urdu
        ? AppLanguage.urdu
        : AppLanguage.english;
    if (nextLang != _language) {
      _language = nextLang;
    }
  }

  @override
  void dispose() {
    _painTextController.dispose();
    super.dispose();
  }

  /// Immediately refreshes the displayed recommended exercises whenever the
  /// user switches Pain Severity (Mild / Moderate / Severe or slider) or taps
  /// a body area.
  void _refreshLivePreview() {
    final text = _painTextController.text.trim();
    if (_selectedAreaKey == null && text.isEmpty) return;

    final updated = PainExerciseRecommender.analyzeAndRecommend(
      inputText: text,
      selectedAreaKey: _selectedAreaKey,
      severity: _severity,
    );
    setState(() => _latestResult = updated);
  }

  void _onSeverityChanged(int newSeverity) {
    setState(() => _severity = newSeverity);
    _refreshLivePreview();
  }

  Future<void> _captureVoiceInput() async {
    setState(() => _listening = true);
    final spoken = await widget.bridge.startVoiceInput(language: _language);
    if (!mounted) return;
    setState(() => _listening = false);

    if (spoken != null && spoken.trim().isNotEmpty) {
      setState(() {
        _painTextController.text = spoken.trim();
        _selectedAreaKey = null;
      });
      _refreshLivePreview();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _language == AppLanguage.urdu
                ? 'آواز ریکارڈ نہیں ہو سکی۔ براہِ کرم دوبارہ کوشش کریں یا ٹائپ کریں۔'
                : 'No speech captured. Please try again or type your pain description.',
          ),
        ),
      );
    }
  }

  Future<void> _analyzeAndSave() async {
    final text = _painTextController.text.trim();
    if (text.isEmpty && _selectedAreaKey == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _language == AppLanguage.urdu
                ? 'براہِ کرم جسم کے نقشے پر ٹیپ کریں، درد لکھیں یا بولیں۔'
                : 'Please tap the body map, type, or speak your pain description first.',
          ),
        ),
      );
      return;
    }

    final result = PainExerciseRecommender.analyzeAndRecommend(
      inputText: text,
      selectedAreaKey: _selectedAreaKey,
      severity: _severity,
    );

    setState(() => _latestResult = result);

    if (result.severeWarning && mounted) {
      await showClinicalSafetyAlert(
        context: context,
        language: _language,
        fromPainfulExercise: false,
      );
    }

    if (result.matched) {
      final record = PainConsultationRecord(
        recordId: 'cons_${DateTime.now().microsecondsSinceEpoch}',
        createdAt: DateTime.now(),
        languageCode: _language.code,
        reportedText: text.isNotEmpty ? text : result.condition(_language),
        detectedConditionEn: result.conditionEn,
        detectedConditionUr: result.conditionUr,
        painAreaKey: result.painAreaKey,
        painSeverity: _severity,
        recommendedExerciseIds: result.exercises.map((e) => e.id).toList(),
      );
      final updated = await widget.store.addConsultationRecord(record);
      if (!mounted) return;
      widget.onAccountUpdated(updated);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _language == AppLanguage.urdu
                ? 'ریکارڈ آپ کی پروفائل ہسٹری میں محفوظ ہو گیا۔'
                : 'Saved to your patient profile history.',
          ),
        ),
      );
    }
  }

  Color _tierBadgeColor(PainSeverityTier tier, ColorScheme scheme) {
    switch (tier) {
      case PainSeverityTier.severe:
        return scheme.errorContainer;
      case PainSeverityTier.moderate:
        return scheme.secondaryContainer;
      case PainSeverityTier.mild:
        return Colors.green.shade100;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PatientAccount?>(
      valueListenable: widget.store.accountListenable,
      builder: (context, liveAccount, _) {
        return _buildContent(context, liveAccount ?? widget.account);
      },
    );
  }

  Widget _buildContent(BuildContext context, PatientAccount activeAccount) {
    final isUrdu = _language == AppLanguage.urdu;
    final scheme = Theme.of(context).colorScheme;
    final tier = PainSeverityTier.fromScore(_severity);

    // Daily progress computation
    final completedToday = activeAccount.completedExerciseIdsToday();
    final targetIds = _latestResult != null && _latestResult!.matched
        ? _latestResult!.exercises.map((e) => e.id).toSet()
        : (activeAccount.history.isNotEmpty
            ? activeAccount.history.first.recommendedExerciseIds.toSet()
            : <String>{});
    final totalTarget = targetIds.isEmpty ? 3 : targetIds.length;
    final completedCount = targetIds.isEmpty
        ? completedToday.length.clamp(0, totalTarget)
        : targetIds.where(completedToday.contains).length;
    final progressValue =
        totalTarget == 0 ? 0.0 : (completedCount / totalTarget).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Greeting & Language Toggle
        Text(
          isUrdu
              ? 'خوش آمدید، ${widget.account.fullName ?? ''}'
              : 'Hello, ${widget.account.fullName ?? 'Patient'}',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SegmentedButton<AppLanguage>(
          segments: const [
            ButtonSegment(
              value: AppLanguage.english,
              label: Text('English'),
              icon: Icon(Icons.translate),
            ),
            ButtonSegment(
              value: AppLanguage.urdu,
              label: Text('اردو'),
              icon: Icon(Icons.translate),
            ),
          ],
          selected: {_language},
          onSelectionChanged: (sel) async {
            final next = sel.first;
            setState(() => _language = next);
            final updated = await widget.store.updatePreferredLanguage(next);
            if (mounted) widget.onAccountUpdated(updated);
          },
        ),
        const SizedBox(height: 14),

        // Daily Progress Tracker Card
        Card(
          color: scheme.primaryContainer.withValues(alpha: 0.45),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isUrdu ? 'آج کی پیش رفت' : "Today's Exercise Progress",
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        isUrdu
                            ? '$totalTarget میں سے $completedCount مکمل'
                            : '$completedCount of $totalTarget completed today',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progressValue,
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Interactive Body Map + Bilingual Text & Voice Input + Live Severity Selector
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isUrdu
                      ? '1. جسم کے نقشے سے درد کی جگہ منتخب کریں'
                      : '1. Tap Where It Hurts (Body Map)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                InteractiveBodyMap(
                  language: _language,
                  selectedAreaKey: _selectedAreaKey,
                  onAreaSelected: (areaKey) {
                    setState(() {
                      _selectedAreaKey =
                          _selectedAreaKey == areaKey ? null : areaKey;
                    });
                    _refreshLivePreview();
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  isUrdu
                      ? '2. یا اپنے درد کی تفصیل لکھیں یا بولیں'
                      : '2. Or Describe Your Pain (Type or Speak)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _painTextController,
                  maxLines: 2,
                  onChanged: (_) {
                    if (_selectedAreaKey != null &&
                        _painTextController.text.trim().isNotEmpty) {
                      setState(() => _selectedAreaKey = null);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: isUrdu
                        ? 'مثال: میری کمر میں درد ہے یا گھٹنے میں اکڑاؤ ہے...'
                        : 'e.g., My lower back hurts when bending, or my shoulder is stiff...',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _listening ? null : _captureVoiceInput,
                        icon: Icon(
                          _listening ? Icons.mic : Icons.mic_none_rounded,
                        ),
                        label: Text(
                          _listening
                              ? (isUrdu ? 'سن رہے ہیں...' : 'Listening...')
                              : (isUrdu ? 'آواز سے بولیں' : 'Speak (Voice)'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.outlined(
                      tooltip: isUrdu ? 'صاف کریں' : 'Clear',
                      onPressed: () {
                        setState(() {
                          _painTextController.clear();
                          _selectedAreaKey = null;
                          _latestResult = null;
                        });
                      },
                      icon: const Icon(Icons.clear),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  isUrdu
                      ? '3. درد کی شدت منتخب کریں: $_severity / 10'
                      : '3. Select Pain Severity: $_severity / 10',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                // Direct Mild / Moderate / Severe buttons synced with slider
                SegmentedButton<PainSeverityTier>(
                  segments: PainSeverityTier.values
                      .map(
                        (t) => ButtonSegment<PainSeverityTier>(
                          value: t,
                          label: Text(
                            t.label(_language),
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                      )
                      .toList(),
                  selected: {tier},
                  onSelectionChanged: (sel) =>
                      _onSeverityChanged(sel.first.defaultScore),
                ),
                Slider(
                  value: _severity.toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  label: '$_severity',
                  onChanged: (v) => _onSeverityChanged(v.round()),
                ),
                const SizedBox(height: 6),
                FilledButton.icon(
                  onPressed: _analyzeAndSave,
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(
                    isUrdu
                        ? 'تجویز کردہ ورزشیں محفوظ کریں اور دیکھیں'
                        : 'Save & Get Recommended Exercises',
                  ),
                ),
              ],
            ),
          ),
        ),

        // Live Recommendation Results
        if (_latestResult != null) ...[
          const SizedBox(height: 18),
          if (!_latestResult!.matched)
            Card(
              color: scheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  isUrdu
                      ? 'درد کی جگہ واضح نہیں ہو سکی۔ براہِ کرم اوپر جسم کے نقشے پر ٹیپ کریں یا کمر، گردن، کندھا، گھٹنا، کلائی یا ٹخنہ لکھیں۔'
                      : 'Could not identify a specific body area. Please tap the body map above or mention back, neck, shoulder, knee, wrist, or ankle.',
                ),
              ),
            )
          else ...[
            Text(
              '${isUrdu ? 'تجویز کردہ ورزشیں برائے:' : 'Recommended for'} ${_latestResult!.condition(_language)}',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '${_latestResult!.severityTier.label(_language)} • ${_latestResult!.severityTier.category(_language)}',
              style: TextStyle(
                color: scheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            ..._latestResult!.exercises.map((exercise) {
              final done = activeAccount.isCompletedToday(exercise.id);
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: CircleAvatar(
                    backgroundColor: done
                        ? Colors.green.shade100
                        : scheme.primaryContainer,
                    child: Icon(
                      done ? Icons.check_circle : Icons.play_circle_fill,
                      color: done
                          ? Colors.green.shade800
                          : scheme.onPrimaryContainer,
                    ),
                  ),
                  title: Text(
                    exercise.name(_language),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(exercise.summary(_language)),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Chip(
                            visualDensity: VisualDensity.compact,
                            backgroundColor: _tierBadgeColor(
                              exercise.targetSeverityTier,
                              scheme,
                            ),
                            label: Text(
                              exercise.targetSeverityTier.label(_language),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              exercise.targetSeverityTier.category(_language),
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                          if (done)
                            Chip(
                              visualDensity: VisualDensity.compact,
                              backgroundColor: Colors.green.shade100,
                              label: Text(
                                isUrdu ? 'آج مکمل' : 'Completed',
                                style: const TextStyle(fontSize: 11),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        exercise.repsGuidance(_language),
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ExerciseDemoScreen(
                          exercise: exercise,
                          initialLanguage: _language,
                          store: widget.store,
                          account: widget.account,
                          onAccountUpdated: widget.onAccountUpdated,
                          initialPainScore: _severity,
                          bridge: widget.bridge,
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
            const SizedBox(height: 8),
            Card(
              color: scheme.errorContainer.withValues(alpha: 0.35),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.health_and_safety_outlined, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isUrdu
                            ? 'یہ ایپ طبی تشخیص کا متبادل نہیں۔ اگر درد بڑھے تو فوراً رک جائیں اور فزیو تھراپسٹ سے مشورہ کریں۔'
                            : 'Non-diagnostic guidance: Stop immediately if pain worsens and consult a physiotherapist.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }
}
