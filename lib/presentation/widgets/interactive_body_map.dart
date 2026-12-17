import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_language.dart';

class _BodyHotspot {
  const _BodyHotspot({
    required this.areaKey,
    required this.labelEn,
    required this.labelUr,
    required this.xFrac,
    required this.yFrac,
  });

  final String areaKey;
  final String labelEn;
  final String labelUr;
  final double xFrac;
  final double yFrac;

  String label(AppLanguage lang) => lang == AppLanguage.urdu ? labelUr : labelEn;
}

/// Interactive anatomical Body Map allowing patients to tap their painful area
/// directly alongside text & voice input (Upgrade #3).
class InteractiveBodyMap extends StatelessWidget {
  const InteractiveBodyMap({
    super.key,
    required this.language,
    required this.selectedAreaKey,
    required this.onAreaSelected,
  });

  final AppLanguage language;
  final String? selectedAreaKey;
  final ValueChanged<String> onAreaSelected;

  static const List<_BodyHotspot> _hotspots = [
    _BodyHotspot(
      areaKey: 'neck',
      labelEn: 'Neck',
      labelUr: 'گردن',
      xFrac: 0.50,
      yFrac: 0.21,
    ),
    _BodyHotspot(
      areaKey: 'shoulder',
      labelEn: 'Shoulder',
      labelUr: 'کندھا',
      xFrac: 0.30,
      yFrac: 0.28,
    ),
    _BodyHotspot(
      areaKey: 'back',
      labelEn: 'Lower Back',
      labelUr: 'کمر',
      xFrac: 0.36,
      yFrac: 0.43,
    ),
    _BodyHotspot(
      areaKey: 'wrist',
      labelEn: 'Wrist / Arm',
      labelUr: 'کلائی',
      xFrac: 0.78,
      yFrac: 0.54,
    ),
    _BodyHotspot(
      areaKey: 'knee',
      labelEn: 'Knee',
      labelUr: 'گھٹنا',
      xFrac: 0.41,
      yFrac: 0.72,
    ),
    _BodyHotspot(
      areaKey: 'ankle',
      labelEn: 'Ankle',
      labelUr: 'ٹخنہ',
      xFrac: 0.58,
      yFrac: 0.90,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isUrdu = language == AppLanguage.urdu;

    return Container(
      height: 290,
      width: double.infinity,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _BodySilhouettePainter(
                    fillColor: scheme.primary.withValues(alpha: 0.12),
                    strokeColor: scheme.primary.withValues(alpha: 0.55),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                left: 12,
                right: 12,
                child: Text(
                  isUrdu
                      ? 'درد کی جگہ منتخب کرنے کے لیے جسم کے حصے پر ٹیپ کریں'
                      : 'Tap a body area to select where it hurts',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              ..._hotspots.map((spot) {
                final isSelected = selectedAreaKey == spot.areaKey;
                final cx = w * spot.xFrac;
                final cy = h * spot.yFrac;

                return Positioned(
                  left: (cx - 44).clamp(4.0, w - 92.0),
                  top: (cy - 18).clamp(24.0, h - 40.0),
                  child: GestureDetector(
                    onTap: () => onAreaSelected(spot.areaKey),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? scheme.error
                            : scheme.surface.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? scheme.error : scheme.primary,
                          width: isSelected ? 2 : 1.3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? scheme.onError
                                  : scheme.primary,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            spot.label(language),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? scheme.onError
                                  : scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _BodySilhouettePainter extends CustomPainter {
  _BodySilhouettePainter({
    required this.fillColor,
    required this.strokeColor,
  });

  final Color fillColor;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final fill = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Head
    final headCenter = Offset(cx, size.height * 0.14);
    canvas.drawCircle(headCenter, 18, fill);
    canvas.drawCircle(headCenter, 18, stroke);

    // Neck
    final neckRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, size.height * 0.22),
        width: 14,
        height: 16,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(neckRect, fill);
    canvas.drawRRect(neckRect, stroke);

    // Torso (shoulders to hips)
    final torso = Path()
      ..moveTo(cx - 34, size.height * 0.26)
      ..quadraticBezierTo(cx, size.height * 0.24, cx + 34, size.height * 0.26)
      ..lineTo(cx + 26, size.height * 0.54)
      ..quadraticBezierTo(cx, size.height * 0.57, cx - 26, size.height * 0.54)
      ..close();
    canvas.drawPath(torso, fill);
    canvas.drawPath(torso, stroke);

    // Arms
    final leftArm = Path()
      ..moveTo(cx - 34, size.height * 0.27)
      ..lineTo(cx - 50, size.height * 0.42)
      ..lineTo(cx - 46, size.height * 0.56);
    final rightArm = Path()
      ..moveTo(cx + 34, size.height * 0.27)
      ..lineTo(cx + 50, size.height * 0.42)
      ..lineTo(cx + 46, size.height * 0.56);

    final limbStroke = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(leftArm, limbStroke);
    canvas.drawPath(rightArm, limbStroke);

    // Legs
    final leftLeg = Path()
      ..moveTo(cx - 16, size.height * 0.55)
      ..lineTo(cx - 20, size.height * 0.74)
      ..lineTo(cx - 18, size.height * 0.92);
    final rightLeg = Path()
      ..moveTo(cx + 16, size.height * 0.55)
      ..lineTo(cx + 20, size.height * 0.74)
      ..lineTo(cx + 18, size.height * 0.92);

    final legStroke = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(leftLeg, legStroke);
    canvas.drawPath(rightLeg, legStroke);
  }

  @override
  bool shouldRepaint(covariant _BodySilhouettePainter oldDelegate) => false;
}
