import 'dart:math' as math;

/// 3D pose landmark with tracking confidence (SRDS Appendix F & G).
class PoseLandmarkPoint {
  const PoseLandmarkPoint({
    required this.x,
    required this.y,
    this.z = 0.0,
    required this.confidence,
  });

  final double x;
  final double y;
  final double z;
  final double confidence;
}

/// Joint-angle calculation with numerical safeguards (SRDS Section 6.2, App G).
///
/// Computes angle θ at vertex B from vectors BA and BC using:
/// θ = arccos((BA · BC) / (||BA|| ||BC||)) * (180 / π)
class JointAngleCalculator {
  const JointAngleCalculator._();

  static const double _epsilon = 1e-6;

  /// Returns `null` if any landmark has low confidence or forms a zero-length
  /// vector, ensuring unreliable corrections are suppressed (FR-17).
  static double? computeAngleDegrees({
    required PoseLandmarkPoint a,
    required PoseLandmarkPoint b,
    required PoseLandmarkPoint c,
    double minConfidence = 0.6,
  }) {
    if (a.confidence < minConfidence ||
        b.confidence < minConfidence ||
        c.confidence < minConfidence) {
      return null;
    }

    final ux = a.x - b.x;
    final uy = a.y - b.y;
    final uz = a.z - b.z;

    final vx = c.x - b.x;
    final vy = c.y - b.y;
    final vz = c.z - b.z;

    final normU = math.sqrt(ux * ux + uy * uy + uz * uz);
    final normV = math.sqrt(vx * vx + vy * vy + vz * vz);

    if (normU < _epsilon || normV < _epsilon) {
      return null;
    }

    final dot = ux * vx + uy * vy + uz * vz;
    final cosine = (dot / (normU * normV)).clamp(-1.0, 1.0);
    return math.acos(cosine) * (180.0 / math.pi);
  }
}
