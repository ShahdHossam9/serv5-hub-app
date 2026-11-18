import 'package:animated_theme_switcher_plus/animated_theme_switcher_plus.dart';
import 'package:flutter/material.dart';

/// Reveals the incoming theme as a rectangle that grows from the top edge
/// downwards. The package drives [sizeRate] from 0 to 1 during the transition.
class TopDownThemeClipper implements ThemeSwitcherClipper {
  const TopDownThemeClipper();

  @override
  Path getClip(Size size, Offset offset, double sizeRate) => Path()
    ..addRect(
      Rect.fromLTWH(0, 0, size.width, size.height * sizeRate.clamp(0.0, 1.0)),
    );

  @override
  bool shouldReclip(
    CustomClipper<Path> oldClipper,
    Offset offset,
    double sizeRate,
  ) => true;
}
