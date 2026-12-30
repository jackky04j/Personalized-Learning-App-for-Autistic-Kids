// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:math' as math;
import 'dart:ui';

/// Normalized stroke templates defined on a 300×300 virtual reference canvas.
/// Each entry maps a lesson `itemKey` to a list of ordered polylines (strokes)
/// so the Tracing Canvas can render exact directional start dots, dashed guides,
/// and evaluate coordinate deviation identically across all screen sizes.
class ReferencePaths {
  ReferencePaths._();

  static const double canvasSize = 300.0;

  static Offset _p(double x, double y) => Offset(x, y);

  static List<Offset> _arcPoints(
    Offset center,
    double rx,
    double ry,
    double startRad,
    double sweepRad, {
    int segments = 24,
  }) {
    return List<Offset>.generate(segments + 1, (i) {
      final t = startRad + sweepRad * (i / segments);
      return Offset(center.dx + rx * math.cos(t), center.dy + ry * math.sin(t));
    });
  }

  static List<List<Offset>> forKey(String itemKey) {
    return _rawForKey(itemKey)
        .map(
          (stroke) => flattenDense(
            <List<Offset>>[stroke],
            step: 5.0,
          ),
        )
        .toList(growable: false);
  }

  static List<List<Offset>> _rawForKey(String itemKey) {
    switch (itemKey) {
      // ---------------- ALPHABETS (A–Z) ----------------
      case 'alphabet_A':
        return [
          [_p(150, 48), _p(78, 252)],
          [_p(150, 48), _p(222, 252)],
          [_p(106, 178), _p(194, 178)],
        ];
      case 'alphabet_B':
        return [
          [_p(92, 52), _p(92, 248)],
          [
            _p(92, 52),
            ..._arcPoints(_p(148, 100), 56, 48, -math.pi / 2, math.pi,
                segments: 16),
            _p(92, 148),
          ],
          [
            _p(92, 148),
            ..._arcPoints(_p(152, 198), 64, 50, -math.pi / 2, math.pi,
                segments: 16),
            _p(92, 248),
          ],
        ];
      case 'alphabet_C':
        return [
          _arcPoints(_p(160, 150), 82, 98, -0.22 * math.pi, -1.56 * math.pi),
        ];
      case 'alphabet_D':
        return [
          [_p(90, 52), _p(90, 248)],
          [
            _p(90, 52),
            ..._arcPoints(_p(122, 150), 102, 98, -math.pi / 2, math.pi,
                segments: 24),
            _p(90, 248),
          ],
        ];
      case 'alphabet_E':
        return [
          [_p(96, 52), _p(96, 248)],
          [_p(96, 52), _p(212, 52)],
          [_p(96, 150), _p(194, 150)],
          [_p(96, 248), _p(212, 248)],
        ];
      case 'alphabet_F':
        return [
          [_p(96, 52), _p(96, 248)],
          [_p(96, 52), _p(212, 52)],
          [_p(96, 148), _p(192, 148)],
        ];
      case 'alphabet_G':
        return [
          [
            ..._arcPoints(
                _p(156, 150), 84, 98, -0.2 * math.pi, -1.65 * math.pi),
            _p(228, 154),
            _p(166, 154),
          ],
        ];
      case 'alphabet_H':
        return [
          [_p(88, 52), _p(88, 248)],
          [_p(212, 52), _p(212, 248)],
          [_p(88, 150), _p(212, 150)],
        ];
      case 'alphabet_I':
        return [
          [_p(106, 54), _p(194, 54)],
          [_p(150, 54), _p(150, 246)],
          [_p(106, 246), _p(194, 246)],
        ];
      case 'alphabet_J':
        return [
          [_p(104, 54), _p(202, 54)],
          [
            _p(174, 54),
            _p(174, 198),
            ..._arcPoints(_p(132, 198), 42, 48, 0, math.pi, segments: 16),
          ],
        ];
      case 'alphabet_K':
        return [
          [_p(94, 52), _p(94, 248)],
          [_p(212, 54), _p(94, 152)],
          [_p(94, 152), _p(214, 248)],
        ];
      case 'alphabet_L':
        return [
          [_p(98, 52), _p(98, 248), _p(214, 248)],
        ];
      case 'alphabet_M':
        return [
          [_p(68, 248), _p(68, 52), _p(150, 168), _p(232, 52), _p(232, 248)],
        ];
      case 'alphabet_N':
        return [
          [_p(86, 248), _p(86, 52), _p(214, 248), _p(214, 52)],
        ];
      case 'alphabet_O':
        return [
          _arcPoints(_p(150, 150), 86, 98, -math.pi / 2, math.pi * 2,
              segments: 28),
        ];
      case 'alphabet_P':
        return [
          [_p(96, 52), _p(96, 248)],
          [
            _p(96, 52),
            ..._arcPoints(_p(150, 106), 60, 54, -math.pi / 2, math.pi,
                segments: 18),
            _p(96, 160),
          ],
        ];
      case 'alphabet_Q':
        return [
          _arcPoints(_p(150, 146), 84, 94, -math.pi / 2, math.pi * 2,
              segments: 28),
          [_p(168, 186), _p(228, 250)],
        ];
      case 'alphabet_R':
        return [
          [_p(92, 52), _p(92, 248)],
          [
            _p(92, 52),
            ..._arcPoints(_p(148, 104), 60, 52, -math.pi / 2, math.pi,
                segments: 16),
            _p(92, 156),
          ],
          [_p(142, 156), _p(218, 248)],
        ];
      case 'alphabet_S':
        return [
          [
            ..._arcPoints(
                _p(152, 102), 54, 48, -0.15 * math.pi, -1.35 * math.pi,
                segments: 16),
            ..._arcPoints(_p(148, 198), 58, 50, -0.5 * math.pi, 1.35 * math.pi,
                segments: 16),
          ],
        ];
      case 'alphabet_T':
        return [
          [_p(68, 56), _p(232, 56)],
          [_p(150, 56), _p(150, 248)],
        ];
      case 'alphabet_U':
        return [
          [
            _p(84, 54),
            _p(84, 180),
            ..._arcPoints(_p(150, 180), 66, 68, math.pi, -math.pi,
                segments: 18),
            _p(216, 54),
          ],
        ];
      case 'alphabet_V':
        return [
          [_p(76, 54), _p(150, 246), _p(224, 54)],
        ];
      case 'alphabet_W':
        return [
          [_p(56, 56), _p(100, 244), _p(150, 128), _p(200, 244), _p(244, 56)],
        ];
      case 'alphabet_X':
        return [
          [_p(78, 56), _p(222, 246)],
          [_p(222, 56), _p(78, 246)],
        ];
      case 'alphabet_Y':
        return [
          [_p(78, 54), _p(150, 152), _p(222, 54)],
          [_p(150, 152), _p(150, 248)],
        ];
      case 'alphabet_Z':
        return [
          [_p(82, 58), _p(218, 58), _p(82, 242), _p(218, 242)],
        ];

      // ---------------- NUMBERS (1–10) ----------------
      case 'number_1':
        return [
          [_p(122, 82), _p(156, 52), _p(156, 248)],
          [_p(116, 248), _p(196, 248)],
        ];
      case 'number_2':
        return [
          [
            ..._arcPoints(_p(150, 102), 62, 50, math.pi, math.pi * 1.15,
                segments: 18),
            _p(88, 246),
            _p(216, 246),
          ],
        ];
      case 'number_3':
        return [
          [
            ..._arcPoints(_p(144, 102), 58, 48, -0.85 * math.pi, 1.35 * math.pi,
                segments: 18),
            ..._arcPoints(_p(144, 198), 64, 50, -0.5 * math.pi, 1.35 * math.pi,
                segments: 18),
          ],
        ];
      case 'number_4':
        return [
          [_p(182, 52), _p(82, 186), _p(224, 186)],
          [_p(182, 52), _p(182, 248)],
        ];
      case 'number_5':
        return [
          [_p(204, 56), _p(100, 56), _p(96, 142)],
          [
            ..._arcPoints(_p(148, 190), 64, 58, -0.85 * math.pi, 1.65 * math.pi,
                segments: 20),
          ],
        ];
      case 'number_6':
        return [
          [
            ..._arcPoints(_p(156, 150), 68, 96, -0.3 * math.pi, -0.85 * math.pi,
                segments: 14),
            ..._arcPoints(_p(150, 192), 58, 56, math.pi, -math.pi * 2,
                segments: 20),
          ],
        ];
      case 'number_7':
        return [
          [_p(84, 58), _p(216, 58), _p(122, 248)],
        ];
      case 'number_8':
        return [
          [
            ..._arcPoints(_p(150, 100), 50, 46, math.pi / 2, math.pi * 2,
                segments: 20),
            ..._arcPoints(_p(150, 196), 58, 52, -math.pi / 2, -math.pi * 2,
                segments: 22),
          ],
        ];
      case 'number_9':
        return [
          _arcPoints(_p(146, 108), 58, 54, 0, math.pi * 2, segments: 22),
          [_p(204, 108), _p(204, 180), _p(152, 248)],
        ];
      case 'number_10':
        return [
          [_p(94, 72), _p(94, 232)],
          _arcPoints(_p(186, 152), 56, 82, -math.pi / 2, math.pi * 2,
              segments: 24),
        ];

      // ---------------- SHAPES ----------------
      case 'shape_circle':
        return [
          _arcPoints(_p(150, 150), 92, 92, -math.pi / 2, math.pi * 2,
              segments: 32),
        ];
      case 'shape_triangle':
        return [
          [_p(150, 56), _p(58, 236), _p(242, 236), _p(150, 56)],
        ];
      case 'shape_square':
        return [
          [_p(64, 64), _p(236, 64), _p(236, 236), _p(64, 236), _p(64, 64)],
        ];
      case 'shape_rectangle':
        return [
          [_p(48, 92), _p(252, 92), _p(252, 208), _p(48, 208), _p(48, 92)],
        ];
      case 'shape_diamond':
        return [
          [_p(150, 50), _p(242, 150), _p(150, 250), _p(58, 150), _p(150, 50)],
        ];
      case 'shape_star':
        {
          final pts = <Offset>[];
          const outer = 98.0;
          const inner = 44.0;
          for (var i = 0; i <= 10; i++) {
            final idx = i % 10;
            final r = idx.isEven ? outer : inner;
            final angle = -math.pi / 2 + idx * math.pi / 5;
            pts.add(_p(150 + r * math.cos(angle), 152 + r * math.sin(angle)));
          }
          return [pts];
        }

      // ---------------- PRE-WRITING LINES ----------------
      case 'line_standing':
        return [
          [_p(150, 48), _p(150, 252)],
        ];
      case 'line_sleeping':
        return [
          [_p(48, 150), _p(252, 150)],
        ];
      case 'line_slant_right':
        return [
          [_p(60, 240), _p(240, 60)],
        ];
      case 'line_slant_left':
        return [
          [_p(60, 60), _p(240, 240)],
        ];
      case 'line_wave':
        return [
          List<Offset>.generate(33, (i) {
            final t = i / 32.0;
            final x = 44.0 + 212.0 * t;
            final y = 150.0 - 58.0 * math.sin(t * math.pi * 2);
            return _p(x, y);
          }),
        ];
      case 'line_zigzag':
        return [
          [
            _p(46, 206),
            _p(98, 94),
            _p(150, 206),
            _p(202, 94),
            _p(254, 206),
          ],
        ];
      default:
        return [
          _arcPoints(_p(150, 150), 90, 90, -math.pi / 2, math.pi * 2,
              segments: 24),
        ];
    }
  }

  /// Dense resampled points for accurate point-to-segment distance checks.
  static List<Offset> flattenDense(
    List<List<Offset>> strokes, {
    double step = 6.0,
  }) {
    final result = <Offset>[];
    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      for (var i = 0; i < stroke.length - 1; i++) {
        final a = stroke[i];
        final b = stroke[i + 1];
        final dist = (b - a).distance;
        final count = math.max(1, (dist / step).ceil());
        for (var j = 0; j < count; j++) {
          result.add(Offset.lerp(a, b, j / count)!);
        }
      }
      result.add(stroke.last);
    }
    return result;
  }
}
