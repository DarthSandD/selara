import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

/// Selara mark: a curl of steam rising from a bowl arc forms the letter S,
/// with one turmeric grain as its dot (the seven-day story in one grain).
/// Concepts considered in DESIGN.md: steam-S (winner), seven-grain circle,
/// bakul weave S. Works monochrome, at icon size, and in dark mode.
class SelaraMark extends StatelessWidget {
  final double size;
  final Color? color;
  final bool grain;
  const SelaraMark({super.key, this.size = 40, this.color, this.grain = true});

  @override
  Widget build(BuildContext context) {
    final c = color ??
        (Theme.of(context).brightness == Brightness.dark
            ? SelaraColors.pandanDark
            : SelaraColors.pandan);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MarkPainter(c, grain)),
    );
  }
}

class _MarkPainter extends CustomPainter {
  final Color color;
  final bool grain;
  _MarkPainter(this.color, this.grain);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.105
      ..strokeCap = StrokeCap.round;

    // Steam S: one continuous curl, top hook sweeping into a lower belly.
    final s = Path()
      ..moveTo(w * 0.66, w * 0.14)
      ..cubicTo(w * 0.58, w * 0.05, w * 0.38, w * 0.06, w * 0.37, w * 0.17)
      ..cubicTo(w * 0.36, w * 0.27, w * 0.50, w * 0.30, w * 0.58, w * 0.35)
      ..cubicTo(w * 0.68, w * 0.41, w * 0.66, w * 0.52, w * 0.54, w * 0.55);
    canvas.drawPath(s, stroke);

    // Bowl arc.
    final bowl = Path()
      ..moveTo(w * 0.20, w * 0.64)
      ..quadraticBezierTo(w * 0.50, w * 1.02, w * 0.80, w * 0.64);
    canvas.drawPath(bowl, stroke);
    canvas.drawLine(
        Offset(w * 0.16, w * 0.64), Offset(w * 0.84, w * 0.64), stroke);

    if (grain) {
      // Turmeric grain: a small tilted ellipse above the S.
      canvas.save();
      canvas.translate(w * 0.78, w * 0.16);
      canvas.rotate(-0.6);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: w * 0.09, height: w * 0.17),
        Paint()..color = SelaraColors.kunyit,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.color != color || old.grain != grain;
}

/// Wordmark: mark + lowercase selara, Jakarta Sans 800, tight tracking.
class SelaraWordmark extends StatelessWidget {
  final double size;
  const SelaraWordmark({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SelaraMark(size: size * 1.25),
        SizedBox(width: size * 0.28),
        Text(
          'selara',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: size,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
            height: 1,
          ),
        ),
      ],
    );
  }
}

/// Seven-grain arc: the signature motif for progress and payoff.
/// Filled grains = progress through the week/setup.
class GrainArc extends StatelessWidget {
  final int filled; // 0..7
  final double size;
  const GrainArc({super.key, this.filled = 7, this.size = 120});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: size,
      height: size * 0.55,
      child: CustomPaint(
        painter: _GrainArcPainter(
          filled,
          dark ? SelaraColors.pandanDark : SelaraColors.pandan,
          dark ? const Color(0xFF2C3830) : SelaraColors.kabut,
        ),
      ),
    );
  }
}

class _GrainArcPainter extends CustomPainter {
  final int filled;
  final Color on;
  final Color off;
  _GrainArcPainter(this.filled, this.on, this.off);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.95);
    final radius = size.width * 0.44;
    for (var i = 0; i < 7; i++) {
      final t = i / 6; // 0..1 across the arc
      final angle = math.pi * (1 - t); // left to right over the top
      final pos = Offset(
        center.dx + radius * math.cos(angle),
        center.dy - radius * 0.82 * math.sin(angle),
      );
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angle - math.pi / 2 + 0.5);
      final isOn = i < filled;
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset.zero,
            width: size.width * 0.055,
            height: size.width * 0.11),
        Paint()..color = isOn ? (i == 6 ? SelaraColors.kunyit : on) : off,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_GrainArcPainter old) => old.filled != filled;
}
