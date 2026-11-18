import 'dart:math' as math;

import 'package:animated_theme_switcher_plus/animated_theme_switcher_plus.dart';
import 'package:flutter/material.dart';

/// Reveals the incoming theme through a circle
/// expanding from the supplied transition origin.
class CircularThemeClipper implements ThemeSwitcherClipper {
  CircularThemeClipper({this.curve = Curves.easeOutCubic});

  final Curve curve;

  Size? _cachedSize;
  Offset? _cachedOffset;
  double _cachedMaxRadius = 0;

  @override
  Path getClip(Size size, Offset offset, double sizeRate) {
    final double progress = curve.transform(sizeRate.clamp(0.0, 1.0));
    final double radius = _maxRadius(size, offset) * progress;

    return Path()..addOval(Rect.fromCircle(center: offset, radius: radius));
  }

  double _maxRadius(Size size, Offset offset) {
    if (_cachedSize == size && _cachedOffset == offset) {
      return _cachedMaxRadius;
    }

    final double dx = math.max(offset.dx.abs(), (size.width - offset.dx).abs());
    final double dy = math.max(
      offset.dy.abs(),
      (size.height - offset.dy).abs(),
    );

    _cachedSize = size;
    _cachedOffset = offset;
    _cachedMaxRadius = math.sqrt(dx * dx + dy * dy);
    return _cachedMaxRadius;
  }

  @override
  bool shouldReclip(
    CustomClipper<Path> oldClipper,
    Offset offset,
    double sizeRate,
  ) => true;
}
