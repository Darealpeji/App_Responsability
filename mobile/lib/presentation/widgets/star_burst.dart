import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'illustrations.dart';

class StarBurst extends StatefulWidget {
  const StarBurst({super.key});

  @override
  State<StarBurst> createState() => StarBurstState();
}

class _Star {
  final double angle;
  final double dist;
  final double size;
  final double delay;
  final Color color;

  _Star({required this.angle, required this.dist, required this.size, required this.delay, required this.color});
}

class StarBurstState extends State<StarBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<_Star> _stars = [];
  bool _big = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
    _controller.addListener(() => setState(() {}));
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _stars.clear();
          _big = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void burst({bool big = false}) {
    final rand = Random();
    final colors = [energyYellow, orange, adventureRed, lilac, successGreen];
    _stars.clear();
    final count = big ? 70 : 26;
    for (var i = 0; i < count; i++) {
      _stars.add(
        _Star(
          angle: rand.nextDouble() * 2 * pi,
          dist: (big ? 300 : 150) * (0.4 + rand.nextDouble() * 0.8),
          size: (big ? 16 : 11) + rand.nextDouble() * (big ? 28 : 14),
          delay: rand.nextDouble() * 0.25,
          color: colors[rand.nextInt(colors.length)],
        ),
      );
    }
    setState(() => _big = big);
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    if (_stars.isEmpty && !_big) return const SizedBox.shrink();
    final size = MediaQuery.of(context).size;
    final center = Offset(size.width / 2, size.height / 2);
    final t = _controller.value;
    return IgnorePointer(
      child: Stack(
        children: [
          CustomPaint(
            painter: _StarPainter(_stars, t, center),
            child: const SizedBox.expand(),
          ),
          if (_big)
            Center(
              child: Transform.scale(
                scale: 0.5 + 1.6 * Curves.elasticOut.transform(t.clamp(0, 1)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ArtIcon(Art.star, size: 96, color: energyYellow),
                    const SizedBox(height: 8),
                    Text('+1 € !', style: Theme.of(context).textTheme.displayLarge?.copyWith(color: orange)),
                    const SizedBox(height: 4),
                    Text(
                      'Semaine parfaite !',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Theme.of(context).brightness == Brightness.dark ? Colors.white : textDark,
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

class _StarPainter extends CustomPainter {
  final List<_Star> stars;
  final double t;
  final Offset center;

  _StarPainter(this.stars, this.t, this.center);

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in stars) {
      final local = (t - s.delay).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final ease = 1 - pow(1 - local, 3).toDouble();
      final pos = Offset(
        center.dx + cos(s.angle) * s.dist * ease,
        center.dy + sin(s.angle) * s.dist * ease - 40 * local,
      );
      final alpha = (1 - local).clamp(0.0, 1.0);
      final path = _starPath(pos, s.size * (0.6 + 0.4 * local));
      final fill = Paint()..color = s.color.withValues(alpha: alpha);
      final stroke = Paint()
        ..color = orange.withValues(alpha: alpha * 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawPath(path, fill);
      canvas.drawPath(path, stroke);
    }
  }

  Path _starPath(Offset c, double r) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final rr = i.isEven ? r : r * 0.45;
      final a = -pi / 2 + i * pi / 5;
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
  bool shouldRepaint(covariant _StarPainter oldDelegate) => oldDelegate.t != t;
}
