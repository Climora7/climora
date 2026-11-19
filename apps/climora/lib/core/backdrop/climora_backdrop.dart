import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// Animated brand backdrop: deep gradient, glows, concentric rings, rotating
/// rounded squares, flowing waves and a pulsing heartbeat line.
/// Honors the OS "reduce motion" setting (renders a still frame).
class ClimoraBackdrop extends StatefulWidget {
  const ClimoraBackdrop({super.key, this.intensity = 1});

  /// 0..1 - lower values calm the decoration (used behind forms).
  final double intensity;

  @override
  State<ClimoraBackdrop> createState() => _ClimoraBackdropState();
}

class _ClimoraBackdropState extends State<ClimoraBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 18));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(
          painter: BackdropPainter(t: _c.value, intensity: widget.intensity),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class BackdropPainter extends CustomPainter {
  BackdropPainter({required this.t, this.intensity = 1});

  final double t; // 0..1 looping
  final double intensity;

  static const _tau = math.pi * 2;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    final unit = math.min(w, h * 0.6).clamp(280.0, 520.0);

    // 1. Base gradient.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.4, -1),
          end: Alignment(0.6, 1),
          colors: [CColors.navyDeep, CColors.navy, Color(0xFF07607A)],
          stops: [0, 0.5, 1],
        ).createShader(rect),
    );

    // 2. Soft glows that drift slowly.
    _glow(canvas, Offset(w * 0.85 + math.sin(t * _tau) * 12, h * 0.12),
        unit * 0.95, CColors.teal, 0.42 * intensity);
    _glow(canvas, Offset(w * 0.08, h * 0.74 + math.cos(t * _tau) * 14),
        unit * 0.85, CColors.tealLight, 0.2 * intensity);

    // 3. Dot grid (top, trailing side).
    final dots = Paint()..color = CColors.mint.withValues(alpha: 0.13 * intensity);
    const gap = 22.0;
    final gx = w * 0.52;
    for (var x = gx; x < w; x += gap) {
      for (var y = h * 0.04; y < h * 0.3; y += gap) {
        canvas.drawCircle(Offset(x, y), 1.2, dots);
      }
    }

    // 4. Concentric rings that "breathe".
    final ringC = Offset(w * 0.86, h * 0.17);
    for (var i = 0; i < 4; i++) {
      final r = unit * (0.2 + i * 0.13) * (1 + 0.018 * math.sin(t * _tau + i));
      canvas.drawCircle(
        ringC,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = CColors.tealLight
              .withValues(alpha: (0.24 - i * 0.04) * intensity),
      );
    }

    // 5. Rotating rounded squares.
    _square(canvas, Offset(w * 0.14, h * 0.3), unit * 0.36, 22 + t * 360 * 0.06,
        fill: CColors.teal.withValues(alpha: 0.16 * intensity));
    _square(canvas, Offset(w * 0.14, h * 0.3), unit * 0.36, -18 - t * 360 * 0.05,
        stroke: CColors.mint.withValues(alpha: 0.22 * intensity));
    _square(canvas, Offset(w * 0.9, h * 0.4), unit * 0.2, 45 + t * 360 * 0.08,
        fill: CColors.mint.withValues(alpha: 0.07 * intensity));

    // 6. Flowing waves.
    for (var i = 0; i < 3; i++) {
      final y = h * (0.58 + i * 0.03);
      final phase = t * _tau + i * 0.9;
      final amp = unit * (0.13 - i * 0.015);
      final path = Path()
        ..moveTo(-20, y)
        ..cubicTo(w * 0.22, y - amp * math.sin(phase), w * 0.38,
            y + amp * math.cos(phase), w * 0.62, y)
        ..cubicTo(w * 0.82, y - amp * math.cos(phase + 1), w * 0.95,
            y + amp * math.sin(phase + 1), w + 20, y);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0 - i * 0.5
          ..shader = LinearGradient(colors: [
            CColors.tealLight.withValues(alpha: 0),
            CColors.tealLight.withValues(alpha: 0.5 * intensity),
            CColors.tealLight.withValues(alpha: 0),
          ]).createShader(Rect.fromLTWH(0, y - amp, w, amp * 2)),
      );
    }

    // 7. Heartbeat line with a travelling highlight.
    final hy = h * 0.47;
    final hb = Path()
      ..moveTo(0, hy)
      ..lineTo(w * 0.28, hy)
      ..lineTo(w * 0.32, hy)
      ..lineTo(w * 0.36, hy - unit * 0.12)
      ..lineTo(w * 0.41, hy + unit * 0.14)
      ..lineTo(w * 0.455, hy - unit * 0.05)
      ..lineTo(w * 0.48, hy)
      ..lineTo(w, hy);
    canvas.drawPath(
      hb,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = CColors.tealLight.withValues(alpha: 0.18 * intensity),
    );
    final metric = hb.computeMetrics().first;
    final len = metric.length;
    final head = len * ((t * 2) % 1);
    final tail = (head - len * 0.18).clamp(0.0, len);
    canvas.drawPath(
      metric.extractPath(tail, head),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = CColors.tealLight.withValues(alpha: 0.75 * intensity),
    );

    // 8. Small accents.
    final plus = Paint()
      ..color = CColors.mint.withValues(alpha: 0.35 * intensity)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    void plusAt(Offset o, double s) {
      canvas.drawLine(o.translate(-s, 0), o.translate(s, 0), plus);
      canvas.drawLine(o.translate(0, -s), o.translate(0, s), plus);
    }

    plusAt(Offset(w * 0.1, h * 0.14), 7);
    plusAt(Offset(w * 0.77, h * 0.32), 5);
    plusAt(Offset(w * 0.18, h * 0.66), 5);
    canvas.drawCircle(Offset(w * 0.38, h * 0.1), 4,
        Paint()..color = CColors.tealLight.withValues(alpha: 0.6 * intensity));
    canvas.drawCircle(Offset(w * 0.62, h * 0.39), 3,
        Paint()..color = CColors.mint.withValues(alpha: 0.5 * intensity));
  }

  void _glow(Canvas c, Offset o, double r, Color color, double alpha) {
    c.drawCircle(
      o,
      r,
      Paint()
        ..shader = RadialGradient(colors: [
          color.withValues(alpha: alpha),
          color.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: o, radius: r)),
    );
  }

  void _square(Canvas c, Offset center, double side, double degrees,
      {Color? fill, Color? stroke}) {
    c.save();
    c.translate(center.dx, center.dy);
    c.rotate(degrees * math.pi / 180);
    final rr = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: side, height: side),
      Radius.circular(side * 0.24),
    );
    if (fill != null) c.drawRRect(rr, Paint()..color = fill);
    if (stroke != null) {
      c.drawRRect(
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = stroke,
      );
    }
    c.restore();
  }

  @override
  bool shouldRepaint(BackdropPainter old) =>
      old.t != t || old.intensity != intensity;
}
