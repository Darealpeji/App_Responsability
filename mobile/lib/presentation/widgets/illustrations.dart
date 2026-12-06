import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Icônes vectorielles originales dessinées au doigt (équivalent Flutter des SVG de Mon Aventure).
enum Art { star, sparkle, trophy, coin, lock, flame, gamepad, check, home, gear }

class ArtIcon extends StatelessWidget {
  final Art art;
  final double size;
  final Color? color;

  const ArtIcon(this.art, {this.size = 24, this.color, super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _ArtIconPainter(art, color),
    );
  }
}

class _ArtIconPainter extends CustomPainter {
  final Art art;
  final Color? color;

  _ArtIconPainter(this.art, this.color);

  static Path _starPath(Offset c, double r, {int points = 5, double inner = 0.45}) {
    final path = Path();
    for (var i = 0; i < points * 2; i++) {
      final rr = i.isEven ? r : r * inner;
      final a = -pi / 2 + i * pi / points;
      final p = Offset(c.dx + rr * cos(a), c.dy + rr * sin(a));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path.close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.save();
    canvas.scale(s);
    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (art) {
      case Art.star:
        fill.color = color ?? energyYellow;
        stroke.color = color ?? energyYellow;
        canvas.drawPath(_starPath(const Offset(12, 12.5), 9), fill);
        stroke.color = const Color(0xFFE0A800);
        canvas.drawPath(_starPath(const Offset(12, 12.5), 9), stroke);
      case Art.sparkle:
        fill.color = color ?? energyYellow;
        canvas.drawPath(_starPath(const Offset(10, 10), 7, points: 4, inner: 0.35), fill);
        fill.color = (color ?? energyYellow).withValues(alpha: 0.7);
        canvas.drawPath(_starPath(const Offset(18.5, 18), 3.6, points: 4, inner: 0.35), fill);
      case Art.trophy:
        fill.color = color ?? energyYellow;
        stroke.color = color ?? energyYellow;
        final cup = Path()
          ..moveTo(7, 4)
          ..lineTo(17, 4)
          ..lineTo(16, 11)
          ..quadraticCurveTo(12, 14, 8, 11)
          ..close();
        canvas.drawPath(cup, fill);
        stroke.color = const Color(0xFFE0A800);
        stroke.strokeWidth = 1.6;
        canvas.drawArc(const Rect.fromLTWH(3.5, 5, 4.5, 5), pi * 0.9, pi * 1.1, false, stroke);
        canvas.drawArc(const Rect.fromLTWH(16, 5, 4.5, 5), -pi * 0.1, pi * 0.2, false, stroke);
        fill.color = color ?? energyYellow;
        canvas.drawRect(const Rect.fromLTWH(10.8, 12.5, 2.4, 3.5), fill);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(7, 16, 10, 3.4), const Radius.circular(1.6)), fill);
      case Art.coin:
        fill.color = color ?? energyYellow;
        stroke.color = const Color(0xFFE0A800);
        canvas.drawCircle(const Offset(12, 12), 9, fill);
        canvas.drawCircle(const Offset(12, 12), 9, stroke);
        final tp = TextPainter(
          text: TextSpan(text: '€', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: textDark, fontFamily: 'Nunito')),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, const Offset(12, 12) - Offset(tp.width / 2, tp.height / 2));
      case Art.lock:
        stroke.color = color ?? gray;
        stroke.strokeWidth = 2.4;
        canvas.drawArc(const Rect.fromLTWH(8, 4, 8, 9), pi, pi, false, stroke);
        fill.color = color ?? gray;
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(5.5, 10.5, 13, 9.5), const Radius.circular(3)), fill);
        fill.color = Colors.white;
        canvas.drawCircle(const Offset(12, 15.2), 1.7, fill);
      case Art.flame:
        fill.color = color ?? orange;
        final flame = Path()
          ..moveTo(12, 2.5)
          ..cubicTo(15.5, 7, 18.5, 9.5, 18.5, 14.5)
          ..arcTo(const Rect.fromLTWH(5.5, 8.5, 13, 13), 0, pi, false)
          ..cubicTo(5.5, 9.5, 8.5, 7, 12, 2.5)
          ..close();
        canvas.drawPath(flame, fill);
        fill.color = energyYellow;
        final inner = Path()
          ..moveTo(12, 9)
          ..cubicTo(13.8, 11.5, 15.5, 12.5, 15.5, 15)
          ..arcTo(const Rect.fromLTWH(8.5, 12, 7, 7), 0, pi, false)
          ..cubicTo(8.5, 12.5, 10.2, 11.5, 12, 9)
          ..close();
        canvas.drawPath(inner, fill);
      case Art.gamepad:
        fill.color = color ?? lilac;
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(2.5, 7.5, 19, 10), const Radius.circular(5)), fill);
        fill.color = Colors.white;
        canvas.drawRect(const Rect.fromLTWH(7.2, 10.6, 1.8, 5), fill);
        canvas.drawRect(const Rect.fromLTWH(5.5, 12.1, 5.2, 1.8), fill);
        canvas.drawCircle(const Offset(15.6, 11.6), 1.3, fill);
        canvas.drawCircle(const Offset(18, 13.9), 1.3, fill);
      case Art.check:
        fill.color = color ?? successGreen;
        canvas.drawCircle(const Offset(12, 12), 10, fill);
        stroke.color = Colors.white;
        stroke.strokeWidth = 2.6;
        final check = Path()
          ..moveTo(7, 12.4)
          ..lineTo(10.6, 16)
          ..lineTo(17, 8.6);
        canvas.drawPath(check, stroke);
      case Art.home:
        fill.color = color ?? primaryBlue;
        final house = Path()
          ..moveTo(12, 3.5)
          ..lineTo(20.5, 10.5)
          ..lineTo(19, 10.5)
          ..lineTo(19, 20)
          ..lineTo(14.5, 20)
          ..lineTo(14.5, 15)
          ..lineTo(9.5, 15)
          ..lineTo(9.5, 20)
          ..lineTo(5, 20)
          ..lineTo(5, 10.5)
          ..lineTo(3.5, 10.5)
          ..close();
        canvas.drawPath(house, fill);
      case Art.gear:
        fill.color = color ?? gray;
        for (var i = 0; i < 8; i++) {
          canvas.save();
          canvas.translate(12, 12);
          canvas.rotate(i * pi / 4);
          canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-1.6, -11.5, 3.2, 4.5), const Radius.circular(1.4)), fill);
          canvas.restore();
        }
        canvas.drawCircle(const Offset(12, 12), 7.2, fill);
        fill.color = Colors.white;
        canvas.drawCircle(const Offset(12, 12), 3, fill);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ArtIconPainter oldDelegate) => oldDelegate.art != art || oldDelegate.color != color;
}

/// Décor de prairie original façon Mon Aventure : ciel, soleil, nuages, collines, chemin, château, arbres, fleurs.
class MeadowScene extends StatelessWidget {
  final double height;

  const MeadowScene({this.height = 190, super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(painter: _MeadowPainter()),
    );
  }
}

class _MeadowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fill = Paint()..style = PaintingStyle.fill;

    final sky = Paint()..shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFBDEFFF), skyColor],
    ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), sky);

    void cloud(double cx, double cy, double s) {
      fill.color = Colors.white;
      canvas.drawOval(Rect.fromCenter(center: Offset(cx - 18 * s, cy + 4 * s), width: 34 * s, height: 20 * s), fill);
      canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy - 4 * s), width: 40 * s, height: 28 * s), fill);
      canvas.drawOval(Rect.fromCenter(center: Offset(cx + 20 * s, cy + 5 * s), width: 30 * s, height: 18 * s), fill);
    }

    fill.color = energyYellow;
    final sun = Offset(w - 46, 34);
    for (var i = 0; i < 8; i++) {
      final a = i * pi / 4;
      final p1 = sun + Offset(cos(a) * 24, sin(a) * 24);
      final p2 = sun + Offset(cos(a) * 32, sin(a) * 32);
      canvas.drawLine(p1, p2, Paint()
        ..color = energyYellow
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round);
    }
    canvas.drawCircle(sun, 17, fill);
    fill.color = const Color(0xFFFFE08A);
    canvas.drawCircle(sun - const Offset(5, 4), 5.5, fill);

    cloud(56, 34, 1);
    cloud(w * 0.42, 24, 0.8);
    cloud(w * 0.72, 48, 0.7);

    fill.color = const Color(0xFF7CC96F);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.12, h + h * 0.42), width: w * 1.1, height: h * 1.5), fill);
    fill.color = const Color(0xFF5FB85E);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.88, h + h * 0.55), width: w * 1.15, height: h * 1.7), fill);
    fill.color = successGreen;
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.5, h + h * 0.62), width: w * 1.3, height: h * 1.75), fill);

    fill.color = cream;
    final path = Path()
      ..moveTo(w * 0.46, h)
      ..quadraticCurveTo(w * 0.36, h * 0.72, w * 0.47, h * 0.52)
      ..quadraticCurveTo(w * 0.56, h * 0.38, w * 0.5, h * 0.3)
      ..lineTo(w * 0.55, h * 0.3)
      ..quadraticCurveTo(w * 0.63, h * 0.42, w * 0.56, h * 0.56)
      ..quadraticCurveTo(w * 0.48, h * 0.76, w * 0.58, h)
      ..close();
    canvas.drawPath(path, fill);

    void tree(double x, double y, double s) {
      fill.color = const Color(0xFF8D5A2B);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y + 12 * s), width: 9 * s, height: 26 * s), Radius.circular(4 * s)), fill);
      fill.color = successGreen;
      canvas.drawCircle(Offset(x, y - 6 * s), 17 * s, fill);
      canvas.drawCircle(Offset(x - 12 * s, y + 4 * s), 11 * s, fill);
      canvas.drawCircle(Offset(x + 12 * s, y + 5 * s), 10 * s, fill);
    }

    void flower(double x, double y, Color petal) {
      fill.color = const Color(0xFF3D8B40);
      canvas.drawLine(Offset(x, y), Offset(x, y - 8), Paint()
        ..color = const Color(0xFF3D8B40)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round);
      fill.color = petal;
      for (var i = 0; i < 5; i++) {
        final a = -pi / 2 + i * 2 * pi / 5;
        canvas.drawCircle(Offset(x + cos(a) * 4.6, y - 9 + sin(a) * 4.6), 3.4, fill);
      }
      fill.color = energyYellow;
      canvas.drawCircle(Offset(x, y - 9), 3, fill);
    }

    tree(w * 0.1, h * 0.66, 1);
    tree(w * 0.9, h * 0.62, 0.85);
    flower(w * 0.22, h * 0.94, adventureRed);
    flower(w * 0.78, h * 0.9, lilac);
    flower(w * 0.66, h * 0.97, primaryBlue);

    final cx = w * 0.5;
    final cy = h * 0.3;
    final s = h / 190;
    void tower(double x) {
      fill.color = lilac;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, cy + 30 * s, 20 * s, 42 * s), Radius.circular(6 * s)), fill);
      fill.color = adventureRed;
      final roof = Path()
        ..moveTo(x - 3 * s, cy + 32 * s)
        ..lineTo(x + 10 * s, cy + 8 * s)
        ..lineTo(x + 23 * s, cy + 32 * s)
        ..close();
      canvas.drawPath(roof, fill);
    }

    tower(cx - 52 * s);
    tower(cx + 32 * s);
    fill.color = Colors.white;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - 18 * s, cy + 46 * s, 36 * s, 26 * s), Radius.circular(6 * s)), fill);
    fill.color = orange;
    final roof = Path()
      ..moveTo(cx - 24 * s, cy + 48 * s)
      ..lineTo(cx, cy + 22 * s)
      ..lineTo(cx + 24 * s, cy + 48 * s)
      ..close();
    canvas.drawPath(roof, fill);
    fill.color = primaryDark;
    canvas.drawPath(
      Path()
        ..moveTo(cx - 5 * s, cy + 72 * s)
        ..lineTo(cx - 5 * s, cy + 60 * s)
        ..arcTo(Rect.fromCenter(center: Offset(cx, cy + 60 * s), width: 10 * s, height: 10 * s), pi, pi, false)
        ..lineTo(cx + 5 * s, cy + 72 * s)
        ..close(),
      fill,
    );
    fill.color = skyColor;
    canvas.drawCircle(Offset(cx - 9 * s, cy + 56 * s), 3 * s, fill);
    canvas.drawCircle(Offset(cx + 9 * s, cy + 56 * s), 3 * s, fill);
    void flag(double x) {
      canvas.drawLine(Offset(x, cy + 8 * s), Offset(x, cy - 6 * s), Paint()
        ..color = textDark
        ..strokeWidth = 2 * s
        ..strokeCap = StrokeCap.round);
      fill.color = energyYellow;
      canvas.drawPath(
        Path()
          ..moveTo(x, cy - 6 * s)
          ..lineTo(x + 12 * s, cy - 3 * s)
          ..lineTo(x, cy)
          ..close(),
        fill,
      );
    }

    flag(cx - 42 * s);
    flag(cx + 42 * s);
  }

  @override
  bool shouldRepaint(covariant _MeadowPainter oldDelegate) => false;
}
