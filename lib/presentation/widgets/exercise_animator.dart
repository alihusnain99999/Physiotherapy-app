import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/models/guided_exercise.dart';

/// Synchronized exercise timer phase (Upgrade #1).
enum ExerciseTimerPhase { ready, move, hold, rest }

/// High-clarity 60 FPS anatomical figure animator with highlighted active joint,
/// posture reference lines, and movement-direction arrow cues (Upgrade #1).
class ExerciseDemoAnimator extends StatelessWidget {
  const ExerciseDemoAnimator({
    super.key,
    required this.animationType,
    required this.progress,
    required this.isPlaying,
    this.timerPhase = ExerciseTimerPhase.move,
    this.remainingSeconds = 0,
  });

  final ExerciseAnimationType animationType;

  /// Normalized cyclic progress in `[0.0, 1.0]`.
  final double progress;
  final bool isPlaying;
  final ExerciseTimerPhase timerPhase;
  final int remainingSeconds;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // Synchronize posture wave with timer phase:
    // - HOLD: stay steadily at peak posture (wave = 1.0)
    // - REST: relax at neutral starting posture (wave = 0.0)
    // - MOVE / READY: smooth sine-wave transition
    final double wave;
    switch (timerPhase) {
      case ExerciseTimerPhase.hold:
        wave = 1.0;
        break;
      case ExerciseTimerPhase.rest:
        wave = 0.0;
        break;
      case ExerciseTimerPhase.move:
      case ExerciseTimerPhase.ready:
        wave = 0.5 - 0.5 * math.cos(progress * 2 * math.pi);
        break;
    }

    final String phaseLabel;
    final Color badgeColor;
    switch (timerPhase) {
      case ExerciseTimerPhase.hold:
        phaseLabel = 'HOLD ${remainingSeconds}s';
        badgeColor = scheme.primaryContainer;
        break;
      case ExerciseTimerPhase.rest:
        phaseLabel = 'REST ${remainingSeconds}s';
        badgeColor = scheme.tertiaryContainer;
        break;
      case ExerciseTimerPhase.move:
        phaseLabel = 'MOVE SMOOTHLY';
        badgeColor = scheme.secondaryContainer;
        break;
      case ExerciseTimerPhase.ready:
        phaseLabel = 'READY';
        badgeColor = scheme.surfaceContainerHighest;
        break;
    }

    return Container(
      height: 255,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            scheme.surfaceContainerLowest,
            scheme.surfaceContainerLow,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _ExerciseFigurePainter(
                type: animationType,
                wave: wave,
                showDirectionCues:
                    isPlaying && timerPhase != ExerciseTimerPhase.rest,
                primaryColor: scheme.primary,
                accentColor: scheme.error,
                bodyColor: scheme.onSurface,
                guideColor: scheme.outlineVariant,
              ),
            ),
          ),
          Positioned(
            top: 10,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    timerPhase == ExerciseTimerPhase.hold
                        ? Icons.timer
                        : timerPhase == ExerciseTimerPhase.rest
                            ? Icons.self_improvement
                            : isPlaying
                                ? Icons.motion_photos_on
                                : Icons.pause_circle_outline,
                    size: 15,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    phaseLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseFigurePainter extends CustomPainter {
  _ExerciseFigurePainter({
    required this.type,
    required this.wave,
    required this.showDirectionCues,
    required this.primaryColor,
    required this.accentColor,
    required this.bodyColor,
    required this.guideColor,
  });

  final ExerciseAnimationType type;
  final double wave;
  final bool showDirectionCues;
  final Color primaryColor;
  final Color accentColor;
  final Color bodyColor;
  final Color guideColor;

  @override
  void paint(Canvas canvas, Size size) {
    final floorY = size.height * 0.85;

    // Subtle clinical alignment grid
    final gridPaint = Paint()
      ..color = guideColor.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    for (var i = 1; i <= 3; i++) {
      final y = size.height * (i * 0.22);
      canvas.drawLine(Offset(16, y), Offset(size.width - 16, y), gridPaint);
    }

    // Exercise mat / floor line
    canvas.drawLine(
      Offset(size.width * 0.08, floorY),
      Offset(size.width * 0.92, floorY),
      Paint()
        ..color = guideColor
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    switch (type) {
      case ExerciseAnimationType.catCow:
        _paintCatCow(canvas, size, floorY);
        break;
      case ExerciseAnimationType.pelvicTilt:
        _paintPelvicTilt(canvas, size, floorY);
        break;
      case ExerciseAnimationType.kneeToChest:
        _paintKneeToChest(canvas, size, floorY);
        break;
      case ExerciseAnimationType.chinTuck:
        _paintChinTuck(canvas, size, floorY);
        break;
      case ExerciseAnimationType.neckSideTilt:
        _paintNeckSideTilt(canvas, size, floorY);
        break;
      case ExerciseAnimationType.pendulumSwing:
        _paintPendulum(canvas, size, floorY);
        break;
      case ExerciseAnimationType.wallWalk:
        _paintWallWalk(canvas, size, floorY);
        break;
      case ExerciseAnimationType.shoulderAbduction:
        _paintShoulderAbduction(canvas, size, floorY);
        break;
      case ExerciseAnimationType.seatedHeelSlide:
        _paintSeatedHeelSlide(canvas, size, floorY);
        break;
      case ExerciseAnimationType.straightLegRaise:
        _paintStraightLegRaise(canvas, size, floorY);
        break;
      case ExerciseAnimationType.miniSquat:
        _paintMiniSquat(canvas, size, floorY);
        break;
      case ExerciseAnimationType.wristStretch:
        _paintWristStretch(canvas, size);
        break;
      case ExerciseAnimationType.anklePump:
        _paintAnklePump(canvas, size, floorY);
        break;
    }
  }

  void _drawLimb(
    Canvas canvas,
    Offset a,
    Offset b, {
    Color? color,
    double width = 7,
  }) {
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = color ?? bodyColor
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawJoint(Canvas canvas, Offset center, {bool highlight = false}) {
    if (highlight) {
      canvas.drawCircle(
        center,
        15 + 4 * wave,
        Paint()..color = primaryColor.withValues(alpha: 0.22),
      );
      canvas.drawCircle(
        center,
        9,
        Paint()..color = primaryColor.withValues(alpha: 0.35),
      );
      canvas.drawCircle(center, 6, Paint()..color = primaryColor);
    } else {
      canvas.drawCircle(center, 4.5, Paint()..color = bodyColor);
    }
  }

  void _drawHead(Canvas canvas, Offset center, {double radius = 15}) {
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = bodyColor.withValues(alpha: 0.08),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = bodyColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );
  }

  /// Draws a clean directional movement cue arrow from [from] toward [to].
  void _drawDirectionArrow(Canvas canvas, Offset from, Offset to) {
    if (!showDirectionCues) return;
    final paint = Paint()
      ..color = accentColor.withValues(alpha: 0.8)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(from, to, paint);

    final angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
    const headLen = 9.0;
    final p1 = Offset(
      to.dx - headLen * math.cos(angle - 0.5),
      to.dy - headLen * math.sin(angle - 0.5),
    );
    final p2 = Offset(
      to.dx - headLen * math.cos(angle + 0.5),
      to.dy - headLen * math.sin(angle + 0.5),
    );
    canvas.drawLine(to, p1, paint);
    canvas.drawLine(to, p2, paint);
  }

  void _paintCatCow(Canvas canvas, Size size, double floorY) {
    final cx = size.width * 0.5;
    final hip = Offset(cx - 58, floorY - 58);
    final shoulder = Offset(cx + 50, floorY - 58);
    final knee = Offset(cx - 58, floorY - 4);
    final foot = Offset(cx - 95, floorY - 4);
    final hand = Offset(cx + 50, floorY - 4);

    final spineOffset = (wave - 0.5) * 46;
    final midSpine = Offset(cx - 4, floorY - 58 - spineOffset);
    final head = Offset(cx + 76, floorY - 70 + spineOffset * 0.45);

    _drawLimb(canvas, hip, knee);
    _drawLimb(canvas, knee, foot);
    _drawLimb(canvas, shoulder, hand);

    final spinePath = Path()
      ..moveTo(hip.dx, hip.dy)
      ..quadraticBezierTo(midSpine.dx, midSpine.dy, shoulder.dx, shoulder.dy);
    canvas.drawPath(
      spinePath,
      Paint()
        ..color = primaryColor
        ..strokeWidth = 8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    _drawLimb(canvas, shoulder, Offset(head.dx - 12, head.dy));
    _drawHead(canvas, head, radius: 13);
    _drawJoint(canvas, midSpine, highlight: true);
    _drawJoint(canvas, hip);
    _drawJoint(canvas, shoulder);

    _drawDirectionArrow(
      canvas,
      Offset(midSpine.dx, midSpine.dy + 16),
      Offset(midSpine.dx, midSpine.dy - 18),
    );
  }

  void _paintPelvicTilt(Canvas canvas, Size size, double floorY) {
    final matY = floorY - 8;
    final head = Offset(size.width * 0.22, matY - 14);
    final shoulder = Offset(size.width * 0.32, matY - 7);
    final lumbar = Offset(size.width * 0.44, matY - 14 + 9 * wave);
    final hip = Offset(size.width * 0.56, matY - 7);
    final knee = Offset(size.width * 0.69, matY - 44);
    final foot = Offset(size.width * 0.80, matY);

    final spinePath = Path()
      ..moveTo(shoulder.dx, shoulder.dy)
      ..quadraticBezierTo(lumbar.dx, lumbar.dy, hip.dx, hip.dy);
    canvas.drawPath(
      spinePath,
      Paint()
        ..color = primaryColor
        ..strokeWidth = 8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    _drawLimb(canvas, hip, knee);
    _drawLimb(canvas, knee, foot);
    _drawHead(canvas, head, radius: 13);
    _drawJoint(canvas, lumbar, highlight: true);
    _drawDirectionArrow(
      canvas,
      Offset(lumbar.dx, lumbar.dy - 26),
      Offset(lumbar.dx, lumbar.dy - 6),
    );
  }

  void _paintKneeToChest(Canvas canvas, Size size, double floorY) {
    final matY = floorY - 8;
    final head = Offset(size.width * 0.20, matY - 14);
    final shoulder = Offset(size.width * 0.30, matY - 6);
    final hip = Offset(size.width * 0.52, matY - 6);

    final restKnee = Offset(size.width * 0.66, matY - 42);
    final restFoot = Offset(size.width * 0.77, matY);
    _drawLimb(canvas, hip, restKnee, color: guideColor, width: 5);
    _drawLimb(canvas, restKnee, restFoot, color: guideColor, width: 5);

    final kneeX = size.width * (0.66 - 0.22 * wave);
    final kneeY = matY - 42 - 38 * wave;
    final activeKnee = Offset(kneeX, kneeY);
    final activeFoot = Offset(kneeX + 26, kneeY + 22);
    final hand = Offset(kneeX - 4, kneeY + 4);

    _drawLimb(canvas, shoulder, hip, width: 8);
    _drawLimb(canvas, hip, activeKnee, color: primaryColor, width: 8);
    _drawLimb(canvas, activeKnee, activeFoot, color: primaryColor, width: 7);
    _drawLimb(canvas, shoulder, hand, width: 5);
    _drawHead(canvas, head, radius: 13);
    _drawJoint(canvas, hip, highlight: true);
    _drawJoint(canvas, activeKnee, highlight: true);

    _drawDirectionArrow(
      canvas,
      Offset(activeKnee.dx + 18, activeKnee.dy - 14),
      Offset(activeKnee.dx - 16, activeKnee.dy - 14),
    );
  }

  void _paintChinTuck(Canvas canvas, Size size, double floorY) {
    final cx = size.width * 0.48;
    final hip = Offset(cx, floorY - 42);
    final shoulder = Offset(cx, floorY - 118);
    final head = Offset(cx + 24 * (1 - wave), floorY - 158);

    // Chair
    _drawLimb(canvas, Offset(cx - 28, floorY - 42), Offset(cx + 36, floorY - 42),
        color: guideColor, width: 4);
    _drawLimb(canvas, Offset(cx - 28, floorY - 42), Offset(cx - 28, floorY),
        color: guideColor, width: 4);

    _drawLimb(canvas, hip, shoulder, width: 8);
    _drawLimb(canvas, shoulder, Offset(head.dx - 4, head.dy + 14),
        color: primaryColor, width: 7);
    _drawHead(canvas, head, radius: 18);
    _drawJoint(canvas, shoulder, highlight: true);
    _drawLimb(canvas, hip, Offset(cx + 42, floorY - 38));
    _drawLimb(canvas, Offset(cx + 42, floorY - 38), Offset(cx + 42, floorY));

    _drawDirectionArrow(
      canvas,
      Offset(head.dx + 34, head.dy + 6),
      Offset(head.dx + 8, head.dy + 6),
    );
  }

  void _paintNeckSideTilt(Canvas canvas, Size size, double floorY) {
    final cx = size.width * 0.5;
    final neckBase = Offset(cx, floorY - 112);
    final leftShoulder = Offset(cx - 44, floorY - 104);
    final rightShoulder = Offset(cx + 44, floorY - 104);
    final tiltAngle = (wave - 0.5) * 0.72;
    final head = Offset(
      neckBase.dx + math.sin(tiltAngle) * 44,
      neckBase.dy - math.cos(tiltAngle) * 44,
    );

    _drawLimb(canvas, leftShoulder, rightShoulder, width: 8);
    _drawLimb(canvas, Offset(cx, floorY - 24), neckBase, width: 9);
    _drawLimb(canvas, leftShoulder, Offset(cx - 50, floorY - 40));
    _drawLimb(canvas, rightShoulder, Offset(cx + 50, floorY - 40));
    _drawLimb(canvas, neckBase, head, color: primaryColor, width: 7);
    _drawHead(canvas, head, radius: 18);
    _drawJoint(canvas, neckBase, highlight: true);

    _drawDirectionArrow(
      canvas,
      Offset(cx - 32, neckBase.dy - 58),
      Offset(cx + 32, neckBase.dy - 58),
    );
  }

  void _paintPendulum(Canvas canvas, Size size, double floorY) {
    final hip = Offset(size.width * 0.36, floorY - 82);
    final shoulder = Offset(size.width * 0.56, floorY - 112);
    final head = Offset(size.width * 0.66, floorY - 122);
    final swingAngle = (wave - 0.5) * 0.95;
    final hand = Offset(
      shoulder.dx + math.sin(swingAngle) * 78,
      shoulder.dy + math.cos(swingAngle) * 78,
    );

    // Table support
    _drawLimb(canvas, Offset(size.width * 0.68, floorY - 76),
        Offset(size.width * 0.86, floorY - 76),
        color: guideColor, width: 5);
    _drawLimb(canvas, Offset(size.width * 0.82, floorY - 76),
        Offset(size.width * 0.82, floorY),
        color: guideColor, width: 4);

    _drawLimb(canvas, hip, Offset(hip.dx - 10, floorY));
    _drawLimb(canvas, hip, Offset(hip.dx + 14, floorY));
    _drawLimb(canvas, hip, shoulder, width: 8);
    _drawHead(canvas, head, radius: 14);
    _drawLimb(canvas, shoulder, hand, color: primaryColor, width: 7);
    _drawJoint(canvas, shoulder, highlight: true);
    _drawJoint(canvas, hand);

    _drawDirectionArrow(
      canvas,
      Offset(shoulder.dx - 28, floorY - 18),
      Offset(shoulder.dx + 28, floorY - 18),
    );
  }

  void _paintWallWalk(Canvas canvas, Size size, double floorY) {
    final wallX = size.width * 0.72;
    // Wall reference
    canvas.drawLine(
      Offset(wallX, 24),
      Offset(wallX, floorY),
      Paint()
        ..color = guideColor
        ..strokeWidth = 5,
    );

    final cx = size.width * 0.44;
    final hip = Offset(cx, floorY - 78);
    final shoulder = Offset(cx, floorY - 140);
    final head = Offset(cx, floorY - 166);
    final handY = floorY - 110 - 65 * wave;
    final hand = Offset(wallX - 4, handY);

    _drawLimb(canvas, hip, Offset(cx - 8, floorY));
    _drawLimb(canvas, hip, Offset(cx + 10, floorY));
    _drawLimb(canvas, hip, shoulder, width: 8);
    _drawHead(canvas, head, radius: 14);
    _drawLimb(canvas, shoulder, hand, color: primaryColor, width: 7);
    _drawJoint(canvas, shoulder, highlight: true);
    _drawJoint(canvas, hand);

    _drawDirectionArrow(
      canvas,
      Offset(wallX + 14, floorY - 105),
      Offset(wallX + 14, floorY - 170),
    );
  }

  void _paintShoulderAbduction(Canvas canvas, Size size, double floorY) {
    final cx = size.width * 0.48;
    final hip = Offset(cx, floorY - 76);
    final shoulderL = Offset(cx - 28, floorY - 140);
    final shoulderR = Offset(cx + 28, floorY - 140);
    final head = Offset(cx, floorY - 168);

    final angleRad = (15 + 125 * wave) * math.pi / 180.0;
    const armLen = 70.0;
    final rightHand = Offset(
      shoulderR.dx + math.sin(angleRad) * armLen,
      shoulderR.dy + math.cos(angleRad) * armLen,
    );

    _drawLimb(canvas, hip, Offset(cx - 18, floorY));
    _drawLimb(canvas, hip, Offset(cx + 18, floorY));
    _drawLimb(canvas, hip, Offset(cx, floorY - 140), width: 9);
    _drawLimb(canvas, shoulderL, shoulderR, width: 8);
    _drawLimb(canvas, shoulderL, Offset(shoulderL.dx - 10, shoulderL.dy + 64));
    _drawLimb(canvas, shoulderR, rightHand, color: primaryColor, width: 8);
    _drawHead(canvas, head, radius: 15);
    _drawJoint(canvas, shoulderR, highlight: true);
    _drawJoint(canvas, rightHand);

    _drawDirectionArrow(
      canvas,
      Offset(shoulderR.dx + 68, shoulderR.dy + 26),
      Offset(shoulderR.dx + 68, shoulderR.dy - 36),
    );
  }

  void _paintSeatedHeelSlide(Canvas canvas, Size size, double floorY) {
    final hip = Offset(size.width * 0.36, floorY - 64);
    final shoulder = Offset(size.width * 0.34, floorY - 134);
    final head = Offset(size.width * 0.34, floorY - 160);
    final knee = Offset(size.width * 0.56, floorY - 64);

    final heelX = size.width * (0.76 - 0.28 * wave);
    final heel = Offset(heelX, floorY - 4);

    _drawLimb(canvas, Offset(hip.dx - 18, hip.dy + 6),
        Offset(knee.dx - 10, hip.dy + 6),
        color: guideColor, width: 5);
    _drawLimb(canvas, Offset(hip.dx - 18, hip.dy + 6),
        Offset(hip.dx - 18, floorY),
        color: guideColor, width: 4);

    _drawLimb(canvas, hip, shoulder, width: 8);
    _drawHead(canvas, head, radius: 14);
    _drawLimb(canvas, hip, knee, color: primaryColor, width: 8);
    _drawLimb(canvas, knee, heel, color: primaryColor, width: 8);
    _drawJoint(canvas, knee, highlight: true);
    _drawJoint(canvas, heel);

    _drawDirectionArrow(
      canvas,
      Offset(size.width * 0.74, floorY - 22),
      Offset(size.width * 0.54, floorY - 22),
    );
  }

  void _paintStraightLegRaise(Canvas canvas, Size size, double floorY) {
    final matY = floorY - 8;
    final head = Offset(size.width * 0.20, matY - 14);
    final shoulder = Offset(size.width * 0.30, matY - 6);
    final hip = Offset(size.width * 0.50, matY - 6);

    final bentKnee = Offset(size.width * 0.62, matY - 44);
    final bentFoot = Offset(size.width * 0.72, matY);
    _drawLimb(canvas, hip, bentKnee, color: guideColor, width: 5);
    _drawLimb(canvas, bentKnee, bentFoot, color: guideColor, width: 5);

    final angleRad = (45 * wave) * math.pi / 180.0;
    const legLen = 115.0;
    final foot = Offset(
      hip.dx + math.cos(angleRad) * legLen,
      hip.dy - math.sin(angleRad) * legLen,
    );

    _drawLimb(canvas, shoulder, hip, width: 8);
    _drawHead(canvas, head, radius: 13);
    _drawLimb(canvas, hip, foot, color: primaryColor, width: 8);
    _drawJoint(canvas, hip, highlight: true);
    _drawJoint(canvas, foot);

    _drawDirectionArrow(
      canvas,
      Offset(size.width * 0.82, matY - 12),
      Offset(size.width * 0.78, matY - 72),
    );
  }

  void _paintMiniSquat(Canvas canvas, Size size, double floorY) {
    final foot = Offset(size.width * 0.52, floorY);
    final knee = Offset(size.width * (0.52 + 0.08 * wave), floorY - 48 + 6 * wave);
    final hip = Offset(size.width * (0.50 - 0.08 * wave), floorY - 96 + 24 * wave);
    final shoulder = Offset(hip.dx + 14 * wave, hip.dy - 62);
    final head = Offset(shoulder.dx + 4, shoulder.dy - 24);
    final hand = Offset(shoulder.dx + 45 * wave, shoulder.dy + 20 * (1 - wave));

    _drawLimb(canvas, foot, knee, color: primaryColor, width: 8);
    _drawLimb(canvas, knee, hip, color: primaryColor, width: 8);
    _drawLimb(canvas, hip, shoulder, width: 8);
    _drawLimb(canvas, shoulder, hand, width: 6);
    _drawHead(canvas, head, radius: 14);
    _drawJoint(canvas, knee, highlight: true);
    _drawJoint(canvas, hip);

    _drawDirectionArrow(
      canvas,
      Offset(hip.dx - 32, floorY - 115),
      Offset(hip.dx - 32, floorY - 72),
    );
  }

  void _paintWristStretch(Canvas canvas, Size size) {
    final elbow = Offset(size.width * 0.24, size.height * 0.54);
    final wrist = Offset(size.width * 0.58, size.height * 0.54);
    final angle = (wave - 0.2) * 1.15;
    final fingers = Offset(
      wrist.dx + math.cos(angle) * 58,
      wrist.dy + math.sin(angle) * 58,
    );

    _drawLimb(canvas, elbow, wrist, width: 10);
    _drawLimb(canvas, wrist, fingers, color: primaryColor, width: 8);
    _drawJoint(canvas, wrist, highlight: true);
    _drawJoint(canvas, elbow);

    _drawDirectionArrow(
      canvas,
      Offset(wrist.dx + 66, wrist.dy - 14),
      Offset(wrist.dx + 58, wrist.dy + 42),
    );
  }

  void _paintAnklePump(Canvas canvas, Size size, double floorY) {
    final knee = Offset(size.width * 0.28, floorY - 52);
    final ankle = Offset(size.width * 0.62, floorY - 46);
    final angle = -0.55 + wave * 1.1;
    final toes = Offset(
      ankle.dx + math.sin(angle) * 48,
      ankle.dy - math.cos(angle) * 48,
    );

    _drawLimb(canvas, knee, ankle, width: 9);
    _drawLimb(canvas, ankle, toes, color: primaryColor, width: 8);
    _drawJoint(canvas, ankle, highlight: true);
    _drawJoint(canvas, knee);

    _drawDirectionArrow(
      canvas,
      Offset(ankle.dx + 44, ankle.dy - 48),
      Offset(ankle.dx - 24, ankle.dy - 48),
    );
  }

  @override
  bool shouldRepaint(covariant _ExerciseFigurePainter oldDelegate) {
    return oldDelegate.wave != wave ||
        oldDelegate.type != type ||
        oldDelegate.showDirectionCues != showDirectionCues;
  }
}
