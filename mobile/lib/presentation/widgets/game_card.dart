import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Carte style Mon Aventure : fond surface, coins 24-28, ombre douce.
class GameCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double radius;

  const GameCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(18),
    this.radius = 28,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color ?? Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadowCard,
      ),
      padding: padding,
      child: child,
    );
  }
}
