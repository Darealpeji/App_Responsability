import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Icônes vectorielles originales dessinées au doigt (équivalent Flutter des SVG de Mon Aventure).
enum Art { star, sparkle, trophy, coin, lock, flame, gamepad, check, home, gear, flag, plate, shirt, chef, broom }

/// Associe l'emoji d'une tâche (donnée backend) à une icône dessinée originale.
Art taskArtFor(String emoji) {
  switch (emoji) {
    case '\u{1F37D}': // couverts
      return Art.plate;
    case '\u{1F454}': // habillage
      return Art.shirt;
    case '\u{1F468}\u{200D}\u{1F373}': // cuisine
      return Art.chef;
    case '\u{1F9F8}': // rangement
      return Art.broom;
    default:
      return Art.sparkle;
  }
}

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

  static Path starPath(Offset c, double r, {int points = 5, double inner = 0.45}) {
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
    path.close();
    return path;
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
        canvas.drawPath(starPath(const Offset(12, 12.5), 9), fill);
        stroke.color = const Color(0xFFE0A800);
        canvas.drawPath(starPath(const Offset(12, 12.5), 9), stroke);
      case Art.sparkle:
        fill.color = color ?? energyYellow;
        canvas.drawPath(starPath(const Offset(10, 10), 7, points: 4, inner: 0.35), fill);
        fill.color = (color ?? energyYellow).withValues(alpha: 0.7);
        canvas.drawPath(starPath(const Offset(18.5, 18), 3.6, points: 4, inner: 0.35), fill);
      case Art.trophy:
        fill.color = color ?? energyYellow;
        stroke.color = color ?? energyYellow;
        final cup = Path()
          ..moveTo(7, 4)
          ..lineTo(17, 4)
          ..lineTo(16, 11)
          ..conicTo(12, 14, 8, 11, 1.0)
          ..close();
        canvas.drawPath(cup, fill);
        stroke.color = const Color(0xFFE0A800);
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
      case Art.flag:
        // drapeau à damier original (motif générique)
        stroke.color = color ?? textDark;
        stroke.strokeWidth = 2;
        canvas.drawLine(const Offset(6, 21), const Offset(6, 3), stroke);
        final cols = 4;
        final rows = 3;
        final cw = 13.0 / cols;
        final ch = 9.0 / rows;
        for (var r = 0; r < rows; r++) {
          for (var c = 0; c < cols; c++) {
            fill.color = (r + c) % 2 == 0 ? (color ?? textDark) : Colors.white;
            canvas.drawRect(Rect.fromLTWH(6 + c * cw, 3 + r * ch, cw, ch), fill);
          }
        }
        stroke.color = (color ?? textDark).withValues(alpha: 0.5);
        stroke.strokeWidth = 0.8;
        canvas.drawRect(const Rect.fromLTWH(6, 3, 13, 9), stroke);
      case Art.plate:
        fill.color = Colors.white;
        stroke.color = color ?? gray;
        canvas.drawCircle(const Offset(12, 12), 8.5, fill);
        canvas.drawCircle(const Offset(12, 12), 8.5, stroke);
        canvas.drawCircle(const Offset(12, 12), 5, stroke);
        // couverts
        stroke.strokeWidth = 1.6;
        canvas.drawLine(const Offset(2.5, 7), const Offset(2.5, 17), stroke);
        canvas.drawLine(const Offset(4.5, 7), const Offset(4.5, 11), stroke);
        canvas.drawLine(const Offset(2.5, 7), const Offset(4.5, 7), stroke);
        canvas.drawLine(const Offset(21, 7), const Offset(21, 17), stroke);
      case Art.shirt:
        fill.color = color ?? primaryBlue;
        final shirt = Path()
          ..moveTo(9, 4)
          ..lineTo(4, 7)
          ..lineTo(6, 10)
          ..lineTo(8, 8.6)
          ..lineTo(8, 20)
          ..lineTo(16, 20)
          ..lineTo(16, 8.6)
          ..lineTo(18, 10)
          ..lineTo(20, 7)
          ..lineTo(15, 4)
          ..conicTo(12, 6.5, 9, 4, 1.0)
          ..close();
        canvas.drawPath(shirt, fill);
      case Art.chef:
        fill.color = Colors.white;
        stroke.color = color ?? gray;
        stroke.strokeWidth = 1.6;
        final hat = Path()
          ..moveTo(7, 13)
          ..conicTo(4, 13, 4, 9, 1.0)
          ..conicTo(4, 5.5, 8, 5, 1.0)
          ..conicTo(9, 2.5, 15, 2.5, 1.0)
          ..conicTo(20, 5, 20, 9, 1.0)
          ..conicTo(20, 13, 17, 13, 1.0)
          ..close();
        canvas.drawPath(hat, fill);
        canvas.drawPath(hat, stroke);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(7, 14, 10, 4), const Radius.circular(1.5)), fill);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(7, 14, 10, 4), const Radius.circular(1.5)), stroke);
      case Art.broom:
        stroke.color = const Color(0xFF8D5A2B);
        stroke.strokeWidth = 2.2;
        canvas.drawLine(const Offset(15, 3), const Offset(9, 13), stroke);
        fill.color = color ?? energyYellow;
        final head = Path()
          ..moveTo(9, 12)
          ..lineTo(4, 20)
          ..lineTo(13, 20)
          ..close();
        canvas.drawPath(head, fill);
        stroke.color = const Color(0xFFE0A800);
        stroke.strokeWidth = 1.4;
        canvas.drawLine(const Offset(6.5, 20), const Offset(6.5, 16.5), stroke);
        canvas.drawLine(const Offset(9.5, 20), const Offset(9.5, 15.5), stroke);
        canvas.drawLine(const Offset(12, 20), const Offset(12, 16.5), stroke);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ArtIconPainter oldDelegate) => oldDelegate.art != art || oldDelegate.color != color;
}

/// Décor original façon course : ciel, soleil, nuages, collines, route avec ligne d'arrivée à damier.
class RaceScene extends StatelessWidget {
  final double height;

  const RaceScene({this.height = 170, super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(painter: _RacePainter()),
    );
  }
}

class _RacePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fill = Paint()..style = PaintingStyle.fill;

    final sky = Paint()
      ..shader = const LinearGradient(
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

    // soleil
    fill.color = energyYellow;
    final sun = Offset(w - 46, 30);
    for (var i = 0; i < 8; i++) {
      final a = i * pi / 4;
      canvas.drawLine(
        sun + Offset(cos(a) * 22, sin(a) * 22),
        sun + Offset(cos(a) * 30, sin(a) * 30),
        Paint()
          ..color = energyYellow
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawCircle(sun, 16, fill);
    fill.color = const Color(0xFFFFE08A);
    canvas.drawCircle(sun - const Offset(5, 4), 5, fill);

    cloud(56, 30, 1);
    cloud(w * 0.4, 22, 0.8);
    cloud(w * 0.68, 42, 0.7);

    // collines
    fill.color = const Color(0xFF7CC96F);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.12, h + h * 0.35), width: w * 1.1, height: h * 1.4), fill);
    fill.color = successGreen;
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.9, h + h * 0.45), width: w * 1.15, height: h * 1.5), fill);

    // route qui s'éloigne vers l'horizon
    final horizonY = h * 0.42;
    final road = Path()
      ..moveTo(w * 0.24, h)
      ..lineTo(w * 0.45, horizonY)
      ..lineTo(w * 0.55, horizonY)
      ..lineTo(w * 0.76, h)
      ..close();
    fill.color = const Color(0xFF8B98A5);
    canvas.drawPath(road, fill);
    // bords blancs
    strokeWhite(double x1, double y1, double x2, double y2) => canvas.drawLine(
          Offset(x1, y1),
          Offset(x2, y2),
          Paint()
            ..color = Colors.white
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
    strokeWhite(w * 0.24, h, w * 0.45, horizonY);
    strokeWhite(w * 0.76, h, w * 0.55, horizonY);
    // ligne centrale jaune en pointillés
    fill.color = energyYellow;
    for (var y = h - 10; y > horizonY + 6; y -= 16) {
      final t = (h - y) / (h - horizonY);
      final hh = 10 * (1 - t * 0.6);
      canvas.drawRect(Rect.fromCenter(center: Offset(w * 0.5, y), width: 5 * (1 - t * 0.5), height: hh), fill);
    }

    // ligne d'arrivée à damier (motif générique original)
    final fy = horizonY + 14;
    final fTop = horizonY + 2;
    final cols = 8;
    final rows = 2;
    final fw = w * 0.30;
    final fx = w * 0.5 - fw / 2;
    final cw = fw / cols;
    final ch = (fy - fTop) / rows;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        fill.color = (r + c) % 2 == 0 ? textDark : Colors.white;
        canvas.drawRect(Rect.fromLTWH(fx + c * cw, fTop + r * ch, cw, ch), fill);
      }
    }
    // poteaux + petits drapeaux
    void poleFlag(double x) {
      canvas.drawLine(
        Offset(x, fy),
        Offset(x, fTop - h * 0.16),
        Paint()
          ..color = textDark
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
      fill.color = adventureRed;
      canvas.drawPath(
        Path()
          ..moveTo(x, fTop - h * 0.16)
          ..lineTo(x + 16, fTop - h * 0.16 + 6)
          ..lineTo(x, fTop - h * 0.16 + 12)
          ..close(),
        fill,
      );
    }

    poleFlag(fx - 4);
    poleFlag(fx + fw + 4);

    // arbres et fleurs
    void tree(double x, double y, double s) {
      fill.color = const Color(0xFF8D5A2B);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y + 12 * s), width: 9 * s, height: 26 * s), Radius.circular(4 * s)), fill);
      fill.color = successGreen;
      canvas.drawCircle(Offset(x, y - 6 * s), 17 * s, fill);
      canvas.drawCircle(Offset(x - 12 * s, y + 4 * s), 11 * s, fill);
      canvas.drawCircle(Offset(x + 12 * s, y + 5 * s), 10 * s, fill);
    }

    void flower(double x, double y, Color petal) {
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

    tree(w * 0.1, h * 0.62, 1);
    tree(w * 0.9, h * 0.58, 0.85);
    flower(w * 0.2, h * 0.95, adventureRed);
    flower(w * 0.82, h * 0.92, lilac);
    flower(w * 0.62, h * 0.98, primaryBlue);
  }

  @override
  bool shouldRepaint(covariant _RacePainter oldDelegate) => false;
}
