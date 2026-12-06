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
  final Widget? icon;

  const GameButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.background = energyYellow,
    this.foreground = primaryDark,
    this.height = buttonMainHeight,
    this.fontSize = 18,
    this.icon,
  });

  const GameButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = buttonMainHeight,
    this.fontSize = 18,
    this.icon,
  })  : background = primaryBlue,
        foreground = Colors.white;

  const GameButton.success({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = buttonMainHeight,
    this.fontSize = 18,
    this.icon,
  })  : background = adventureRed,
        foreground = Colors.white;

  const GameButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = buttonMainHeight,
    this.fontSize = 18,
    this.icon,
  })  : background = adventureRed,
        foreground = Colors.white;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _pressed = false;

  void _down(_) {
    if (widget.onPressed == null) return;
    setState(() => _pressed = true);
  }

  void _up(_) {
    if (widget.onPressed == null) return;
    setState(() => _pressed = false);
    HapticFeedback.lightImpact();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final relief = Color.lerp(widget.background, Colors.black, 0.22)!;
    return GestureDetector(
      onTapDown: _down,
      onTapUp: _up,
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: SizedBox(
          height: widget.height + 5,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: widget.height,
                child: Container(
                  decoration: BoxDecoration(color: relief, borderRadius: BorderRadius.circular(radiusButton)),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: widget.height,
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: widget.background,
                    borderRadius: BorderRadius.circular(radiusButton),
                    boxShadow: const [BoxShadow(color: Color.fromRGBO(0, 50, 100, 0.12), blurRadius: 10, offset: Offset(0, 4))],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[widget.icon!, const SizedBox(width: 8)],
                      Flexible(
                        child: Text(
                          widget.label,
                          textAlign: TextAlign.center,
                          style: headingFont(fontSize: widget.fontSize, fontWeight: FontWeight.w600, color: widget.foreground),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
