import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';

class GameButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final double height;
  final double fontSize;

  const GameButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.background = energyYellow,
    this.foreground = primaryDark,
    this.height = buttonMainHeight,
    this.fontSize = 18,
  });

  const GameButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = buttonMainHeight,
    this.fontSize = 18,
  })  : background = primaryBlue,
        foreground = Colors.white;

  const GameButton.success({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = buttonMainHeight,
    this.fontSize = 18,
  })  : background = successGreen,
        foreground = Colors.white;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _pressed = false;

  void _down(_) => setState(() => _pressed = true);
  void _up(_) {
    setState(() => _pressed = false);
    HapticFeedback.lightImpact();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final relief = Color.lerp(widget.background, Colors.black, 0.22)!;
    return GestureDetector(
      onTapDown: widget.onPressed == null ? null : _down,
      onTapUp: widget.onPressed == null ? null : _up,
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 6,
              decoration: BoxDecoration(color: relief, borderRadius: BorderRadius.circular(radiusButton)),
            ),
            Transform.translate(
              offset: const Offset(0, -6),
              child: Container(
                height: widget.height,
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.background,
                  borderRadius: BorderRadius.circular(radiusButton),
                  boxShadow: const [BoxShadow(color: Color.fromRGBO(0, 50, 100, 0.12), blurRadius: 10, offset: Offset(0, 4))],
                ),
                child: Text(
                  widget.label,
                  style: headingFont(fontSize: widget.fontSize, fontWeight: FontWeight.w600, color: widget.foreground),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
