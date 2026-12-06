import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';

/// Bouton style Mon Aventure : gros bouton arrondi avec relief inférieur,
/// état pressé (scale), état désactivé visible. Variantes : primaire (jaune),
/// secondaire (bleu), succès (vert), action (rouge), clair (retour).
class GameButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final double height;
  final double fontSize;
  final bool gradient;
  final bool bordered;
  final Widget? icon;

  const GameButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.background = energyYellow,
    this.foreground = textDark,
    this.height = buttonMainHeight,
    this.fontSize = 18,
    this.gradient = true,
    this.bordered = false,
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
        foreground = Colors.white,
        gradient = false,
        bordered = false;

  const GameButton.success({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = buttonMainHeight,
    this.fontSize = 18,
    this.icon,
  })  : background = successGreen,
        foreground = Colors.white,
        gradient = false,
        bordered = false;

  const GameButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = buttonMainHeight,
    this.fontSize = 18,
    this.icon,
  })  : background = adventureRed,
        foreground = Colors.white,
        gradient = false,
        bordered = false;

  const GameButton.light({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 52,
    this.fontSize = 16,
    this.icon,
  })  : background = Colors.white,
        foreground = primaryDark,
        gradient = false,
        bordered = true;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  void _down(_) => setState(() => _pressed = true);

  void _up(_) {
    setState(() => _pressed = false);
    HapticFeedback.lightImpact();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final relief = widget.bordered ? locked : Color.lerp(widget.background, Colors.black, 0.22)!;
    final faceDecoration = BoxDecoration(
      gradient: widget.gradient
          ? LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color.lerp(widget.background, Colors.white, 0.25)!, widget.background],
            )
          : null,
      color: widget.gradient ? null : widget.background,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(radiusButton)),
      border: widget.bordered ? Border.all(color: locked, width: 2) : null,
      boxShadow: const [BoxShadow(color: Color.fromRGBO(0, 50, 100, 0.12), blurRadius: 10, offset: Offset(0, 4))],
    );
    return Opacity(
      opacity: _enabled ? 1.0 : 0.55,
      child: GestureDetector(
        onTapDown: _enabled ? _down : null,
        onTapUp: _enabled ? _up : null,
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.95 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: widget.height,
                width: double.infinity,
                alignment: Alignment.center,
                decoration: faceDecoration,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null) ...[widget.icon!, const SizedBox(width: 10)],
                    Flexible(
                      child: Text(
                        widget.label,
                        style: headingFont(fontSize: widget.fontSize, fontWeight: FontWeight.w600, color: widget.foreground),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: relief,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(radiusButton)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
