import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_language.dart';
import '../../domain/models/guided_exercise.dart';
import '../../domain/models/patient_account.dart';
import '../../services/platform/android_native_bridge.dart';
import '../../services/storage/local_account_store.dart';
import '../widgets/exercise_animator.dart';
import '../widgets/safety_alert_dialog.dart';

/// Interactive exercise demo screen with a strictly sequential, zero-skip
/// bilingual TTS queue (Bug #1 Fix) + synchronized Hold/Rest timer & check-in.
class ExerciseDemoScreen extends StatefulWidget {
  const ExerciseDemoScreen({
    super.key,
    required this.exercise,
    required this.initialLanguage,
    this.store,
    this.account,
    this.onAccountUpdated,
    this.initialPainScore = 5,
    this.bridge = const AndroidNativeBridge(),
  });

  final GuidedExercise exercise;
  final AppLanguage initialLanguage;
  final LocalAccountStore? store;
  final PatientAccount? account;
  final ValueChanged<PatientAccount>? onAccountUpdated;
  final int initialPainScore;
  final AndroidNativeBridge bridge;

  @override
  State<ExerciseDemoScreen> createState() => _ExerciseDemoScreenState();
}

class _ExerciseDemoScreenState extends State<ExerciseDemoScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late AppLanguage _language;
  late int _prePainScore;

  Timer? _countdownTimer;
  int _queueRunId = 0;

  bool _isPlaying = false;
  bool _isMuted = false;

  /// UI speed preset: `0.5`, `0.75` (calm default), or `1.0`.
  double _speedPreset = 0.75;
  int _activeStepIndex = 0;
  String? _currentSpokenCaption;

  // Guided Hold & Rest timer state
  ExerciseTimerPhase _timerPhase = ExerciseTimerPhase.ready;
  int _remainingSeconds = 0;
  bool _completedThisSession = false;

  @override
  void initState() {
    super.initState();
    _language = widget.initialLanguage == AppLanguage.urdu
        ? AppLanguage.urdu
        : AppLanguage.english;
    _prePainScore = widget.initialPainScore.clamp(1, 10);
    _speedPreset = widget.account?.audioSpeedPreference ?? 0.75;
    _completedThisSession =
        widget.account?.isCompletedToday(widget.exercise.id) ?? false;
    _controller = AnimationController(
      vsync: this,
      duration: _animationDuration,
    );
  }

  @override
  void dispose() {
    _queueRunId++;
    _countdownTimer?.cancel();
    widget.bridge.stopSpeaking();
    _controller.dispose();
    super.dispose();
  }

  /// Maps UI speed preset to a calm, clear Android TTS rate.
  double get _ttsRate {
    if (_speedPreset <= 0.55) return 0.48;
    if (_speedPreset <= 0.8) return 0.65;
    return 0.88;
  }

  Duration get _animationDuration {
    if (_speedPreset <= 0.55) return const Duration(seconds: 7);
    if (_speedPreset <= 0.8) return const Duration(seconds: 5);
    return const Duration(seconds: 4);
  }

  Future<void> _startOrResume() async {
    _queueRunId++;
    final runId = _queueRunId;
    await widget.bridge.stopSpeaking();
    if (!mounted) return;

    setState(() {
      _isPlaying = true;
      if (_timerPhase == ExerciseTimerPhase.ready) {
        _timerPhase = ExerciseTimerPhase.move;
      }
    });
    _controller.duration = _animationDuration;
    _controller.repeat();
    unawaited(_runSequentialSpeechQueue(runId));
  }

  Future<void> _pause() async {
    _queueRunId++;
    _countdownTimer?.cancel();
    _controller.stop();
    await widget.bridge.stopSpeaking();
    if (!mounted) return;
    setState(() => _isPlaying = false);
  }

  Future<void> _replayFromStart() async {
    _queueRunId++;
    final runId = _queueRunId;
    _countdownTimer?.cancel();
    await widget.bridge.stopSpeaking();
    if (!mounted) return;

    _controller.reset();
    setState(() {
      _activeStepIndex = 0;
      _timerPhase = ExerciseTimerPhase.move;
      _remainingSeconds = 0;
      _currentSpokenCaption = null;
      _isPlaying = true;
    });
    _controller.duration = _animationDuration;
    _controller.repeat();
    unawaited(_runSequentialSpeechQueue(runId));
  }

  Future<void> _stopAndReset() async {
    _queueRunId++;
    _countdownTimer?.cancel();
    _controller.reset();
    await widget.bridge.stopSpeaking();
    if (!mounted) return;
    setState(() {
      _isPlaying = false;
      _activeStepIndex = 0;
      _timerPhase = ExerciseTimerPhase.ready;
      _remainingSeconds = 0;
      _currentSpokenCaption = null;
    });
  }

  bool _isRunActive(int runId) =>
      mounted && _isPlaying && runId == _queueRunId;

  /// Strictly sequential speech queue (Bug #1 Fix):
  /// Speaks Step N completely -> waits for 100% TTS completion -> pauses 800ms
  /// -> speaks Hold/Rest cue completely -> runs countdown -> advances to N+1.
  /// Never triggers speech from a periodic timer or animation tick.
  Future<void> _runSequentialSpeechQueue(int runId) async {
    while (_isRunActive(runId)) {
      final step = widget.exercise.steps[_activeStepIndex];
      final stepSpeech =
          '${step.title(_language)}. ${step.instruction(_language)}';

      if (_activeStepIndex == 2) {
        await _speakPhraseSequentially(stepSpeech, runId);
        if (!_isRunActive(runId)) return;
        await Future<void>.delayed(const Duration(milliseconds: 800));
        if (!_isRunActive(runId)) return;

        final holdCue = _language == AppLanguage.urdu
            ? 'اب ${widget.exercise.holdSeconds} سیکنڈ کے لیے روکیں'
            : 'Now hold for ${widget.exercise.holdSeconds} seconds.';
        await _speakPhraseSequentially(holdCue, runId);
        if (!_isRunActive(runId)) return;

        await _runSilentCountdown(
          phase: ExerciseTimerPhase.hold,
          seconds: widget.exercise.holdSeconds,
          runId: runId,
        );
      } else if (_activeStepIndex == 3) {
        await _speakPhraseSequentially(stepSpeech, runId);
        if (!_isRunActive(runId)) return;
        await Future<void>.delayed(const Duration(milliseconds: 800));
        if (!_isRunActive(runId)) return;

        final restCue = _language == AppLanguage.urdu
            ? 'اب ${widget.exercise.restSeconds} سیکنڈ آرام کریں'
            : 'Now rest for ${widget.exercise.restSeconds} seconds.';
        await _speakPhraseSequentially(restCue, runId);
        if (!_isRunActive(runId)) return;

        await _runSilentCountdown(
          phase: ExerciseTimerPhase.rest,
          seconds: widget.exercise.restSeconds,
          runId: runId,
        );
      } else {
        if (mounted) setState(() => _timerPhase = ExerciseTimerPhase.move);
        await _speakPhraseSequentially(stepSpeech, runId);
        if (!_isRunActive(runId)) return;
        await Future<void>.delayed(const Duration(milliseconds: 800));
      }

      if (!_isRunActive(runId)) return;
      setState(() {
        _activeStepIndex =
            (_activeStepIndex + 1) % widget.exercise.steps.length;
      });
    }
  }

  /// Speaks a single phrase and awaits 100% completion before returning.
  Future<void> _speakPhraseSequentially(String phrase, int runId) async {
    if (mounted) {
      setState(() => _currentSpokenCaption = phrase);
    }
    if (_isMuted) {
      await Future<void>.delayed(const Duration(seconds: 3));
      return;
    }
    final completed = await widget.bridge.speak(
      text: phrase,
      language: _language,
      rate: _ttsRate,
    );
    // If TTS wasn't available (e.g., headless test), wait briefly so UI reads cleanly.
    if (!completed && _isRunActive(runId)) {
      await Future<void>.delayed(const Duration(seconds: 2));
    }
  }

  /// Runs the Hold or Rest countdown WITHOUT firing any overlapping TTS calls.
  Future<void> _runSilentCountdown({
    required ExerciseTimerPhase phase,
    required int seconds,
    required int runId,
  }) async {
    final completer = Completer<void>();
    _countdownTimer?.cancel();

    setState(() {
      _timerPhase = phase;
      _remainingSeconds = seconds;
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isRunActive(runId)) {
        timer.cancel();
        if (!completer.isCompleted) completer.complete();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() => _remainingSeconds = 0);
        if (!completer.isCompleted) completer.complete();
      } else {
        setState(() => _remainingSeconds -= 1);
      }
    });

    await completer.future;
  }

  Future<void> _replayCurrentStep() async {
    final step = widget.exercise.steps[_activeStepIndex];
    final phrase = '${step.title(_language)}. ${step.instruction(_language)}';
    setState(() => _currentSpokenCaption = phrase);

    if (_isPlaying) {
      // Restart queue cleanly from the current step.
      _queueRunId++;
      final runId = _queueRunId;
      _countdownTimer?.cancel();
      await widget.bridge.stopSpeaking();
      if (!mounted) return;
      unawaited(_runSequentialSpeechQueue(runId));
    } else if (!_isMuted) {
      await widget.bridge.stopSpeaking();
      await widget.bridge.speak(
        text: phrase,
        language: _language,
        rate: _ttsRate,
      );
    }
  }

  Future<void> _jumpToStep(int index) async {
    setState(() {
      _activeStepIndex = index;
      _remainingSeconds = 0;
    });
    await _replayCurrentStep();
  }

  Future<void> _applySpeedPreset(double preset) async {
    setState(() => _speedPreset = preset);
    if (widget.store != null) {
      final updated = await widget.store!.updateAudioSpeedPreference(preset);
      if (mounted) widget.onAccountUpdated?.call(updated);
    }
    if (_isPlaying) {
      _controller.duration = _animationDuration;
      _controller.repeat();
      // Immediately apply new speech rate by cleanly restarting current step.
      await _replayCurrentStep();
    }
  }

  Future<void> _changeLanguage(AppLanguage lang) async {
    setState(() => _language = lang);
    if (_isPlaying) {
      await _replayCurrentStep();
    }
  }

  Future<void> _openMarkCompletedSheet() async {
    await _pause();
    if (!mounted) return;

    final isUrdu = _language == AppLanguage.urdu;
    int postPain = _prePainScore;
    PostExerciseFeedback feedback = PostExerciseFeedback.feltGood;

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Directionality(
              textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  24 + MediaQuery.of(ctx).viewInsets.bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isUrdu
                          ? 'ورزش کے بعد کی کیفیت'
                          : 'Post-Exercise Check-In',
                      style: Theme.of(ctx)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isUrdu
                          ? 'ورزش کے بعد درد کی شدت: $postPain / 10 (پہلے: $_prePainScore / 10)'
                          : 'Pain After Exercise: $postPain / 10 (Before: $_prePainScore / 10)',
                      style: Theme.of(ctx).textTheme.labelLarge,
                    ),
                    Slider(
                      value: postPain.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      label: '$postPain',
                      onChanged: (v) =>
                          setSheetState(() => postPain = v.round()),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isUrdu
                          ? 'یہ ورزش کرتے وقت کیسا محسوس ہوا؟'
                          : 'How did this exercise feel?',
                      style: Theme.of(ctx).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<PostExerciseFeedback>(
                      segments: PostExerciseFeedback.values
                          .map(
                            (fb) => ButtonSegment<PostExerciseFeedback>(
                              value: fb,
                              label: Text(
                                fb.label(_language),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          )
                          .toList(),
                      selected: {feedback},
                      onSelectionChanged: (s) =>
                          setSheetState(() => feedback = s.first),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      icon: const Icon(Icons.check_circle),
                      label: Text(
                        isUrdu ? 'مکمل محفوظ کریں' : 'Save & Mark Completed',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (confirmed != true || !mounted) return;

    if (widget.store != null) {
      final record = ExerciseCompletionRecord(
        completionId: 'comp_${DateTime.now().microsecondsSinceEpoch}',
        exerciseId: widget.exercise.id,
        completedAt: DateTime.now(),
        prePainScore: _prePainScore,
        postPainScore: postPain,
        feedback: feedback,
      );
      final updated = await widget.store!.addExerciseCompletion(record);
      if (!mounted) return;
      widget.onAccountUpdated?.call(updated);
    }

    setState(() => _completedThisSession = true);

    if (feedback == PostExerciseFeedback.painful || postPain >= 7) {
      await showClinicalSafetyAlert(
        context: context,
        language: _language,
        fromPainfulExercise: true,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isUrdu
                ? 'شاباش! ورزش مکمل ہو گئی اور آپ کی پروفائل میں محفوظ کر دی گئی۔'
                : 'Great job! Exercise marked completed and saved to your progress.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = _language == AppLanguage.urdu;
    final scheme = Theme.of(context).colorScheme;
    final activeStep = widget.exercise.steps[_activeStepIndex];
    final displayedCaption =
        _currentSpokenCaption ?? activeStep.instruction(_language);

    return Directionality(
      textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.exercise.name(_language)),
          actions: [
            IconButton(
              tooltip: _isMuted ? 'Unmute Voice' : 'Mute Voice',
              icon: Icon(_isMuted ? Icons.volume_off : Icons.volume_up),
              onPressed: () async {
                setState(() => _isMuted = !_isMuted);
                if (_isMuted) {
                  await widget.bridge.stopSpeaking();
                } else if (_isPlaying) {
                  await _replayCurrentStep();
                }
              },
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Language selector
            SegmentedButton<AppLanguage>(
              segments: const [
                ButtonSegment(
                  value: AppLanguage.english,
                  label: Text('English Audio'),
                ),
                ButtonSegment(
                  value: AppLanguage.urdu,
                  label: Text('اردو آڈیو'),
                ),
              ],
              selected: {_language},
              onSelectionChanged: (s) => _changeLanguage(s.first),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: const Icon(Icons.tune, size: 16),
                  label: Text(widget.exercise.targetSeverityTier.label(_language)),
                ),
                Chip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    widget.exercise.targetSeverityTier.category(_language),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: const Icon(Icons.timer_outlined, size: 16),
                  label: Text(
                    isUrdu
                        ? 'روکیں ${widget.exercise.holdSeconds}s • آرام ${widget.exercise.restSeconds}s'
                        : 'Hold ${widget.exercise.holdSeconds}s • Rest ${widget.exercise.restSeconds}s',
                  ),
                ),
                if (_completedThisSession)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    backgroundColor: Colors.green.shade100,
                    avatar: const Icon(Icons.check_circle,
                        size: 16, color: Colors.green),
                    label: Text(isUrdu ? 'مکمل شدہ' : 'Completed Today'),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Synchronized Anatomical Animation + Hold/Rest Badge
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return ExerciseDemoAnimator(
                  animationType: widget.exercise.animationType,
                  progress: _controller.value,
                  isPlaying: _isPlaying,
                  timerPhase: _timerPhase,
                  remainingSeconds: _remainingSeconds,
                );
              },
            ),
            const SizedBox(height: 12),

            // Play / Pause / Replay / Stop Controls
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _isPlaying ? _pause : _startOrResume,
                    icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                    label: Text(
                      _isPlaying
                          ? (isUrdu ? 'روکیں' : 'Pause')
                          : (isUrdu ? 'شروع کریں' : 'Play'),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _replayFromStart,
                  icon: const Icon(Icons.replay),
                  label: Text(isUrdu ? 'دوبارہ' : 'Replay'),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: isUrdu ? 'بند کریں' : 'Stop',
                  style: IconButton.styleFrom(
                    backgroundColor: scheme.errorContainer,
                    foregroundColor: scheme.onErrorContainer,
                  ),
                  onPressed: _stopAndReset,
                  icon: const Icon(Icons.stop),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Audio Speed Control (0.5x / 0.75x / 1.0x) — applies immediately
            Row(
              children: [
                Text(
                  isUrdu ? 'آواز کی رفتار:' : 'Audio Speed:',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SegmentedButton<double>(
                    segments: const [
                      ButtonSegment(value: 0.5, label: Text('0.5x')),
                      ButtonSegment(value: 0.75, label: Text('0.75x')),
                      ButtonSegment(value: 1.0, label: Text('1.0x')),
                    ],
                    selected: {_speedPreset},
                    onSelectionChanged: (s) => _applySpeedPreset(s.first),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Live Currently-Spoken Caption Card
            Card(
              color: scheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.campaign, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${isUrdu ? 'مرحلہ' : 'Step'} ${activeStep.stepNumber}: ${activeStep.title(_language)}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _replayCurrentStep,
                          icon: const Icon(Icons.replay, size: 18),
                          label: Text(isUrdu ? 'دوبارہ سنیں' : 'Replay Step'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      displayedCaption,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Pre-Exercise Pain Slider + Mark as Completed
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isUrdu
                          ? 'ورزش سے پہلے درد کی شدت: $_prePainScore / 10'
                          : 'Pre-Exercise Pain Check-In: $_prePainScore / 10',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    Slider(
                      value: _prePainScore.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      label: '$_prePainScore',
                      onChanged: (v) =>
                          setState(() => _prePainScore = v.round()),
                    ),
                    const SizedBox(height: 6),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _openMarkCompletedSheet,
                      icon: const Icon(Icons.check_circle_outline),
                      label: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          isUrdu
                              ? 'ورزش مکمل نشان زد کریں'
                              : 'Mark as Completed',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Full Step-by-Step List
            Text(
              isUrdu ? 'مرحلہ وار ہدایات' : 'Step-by-Step Instructions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            ...List.generate(widget.exercise.steps.length, (i) {
              final step = widget.exercise.steps[i];
              final isCurrent = i == _activeStepIndex;
              return Card(
                elevation: isCurrent ? 2 : 0,
                color: isCurrent ? scheme.secondaryContainer : null,
                child: ListTile(
                  leading: CircleAvatar(child: Text('${step.stepNumber}')),
                  title: Text(step.title(_language)),
                  subtitle: Text(step.instruction(_language)),
                  trailing: const Icon(Icons.volume_up_outlined, size: 20),
                  onTap: () => _jumpToStep(i),
                ),
              );
            }),
            const SizedBox(height: 10),

            // Safety Reminder
            Card(
              color: scheme.errorContainer.withValues(alpha: 0.45),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.health_and_safety_outlined),
                    const SizedBox(width: 10),
                    Expanded(child: Text(widget.exercise.safetyTip(_language))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
