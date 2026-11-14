import 'package:flutter/material.dart';

/// Staggered entry animation with fade-in and smooth slide-up effect.
/// (AR: أنيميشن دخول تدريجي مع تلاشي وحركة انزلاق لأعلى)
class StaggeredFadeSlideAnimation extends StatelessWidget {
  const StaggeredFadeSlideAnimation({
    super.key,
    required this.index,
    required this.child,
    this.baseDuration = const Duration(milliseconds: 350),
    this.offsetDistance = 24.0,
    this.curve = Curves.easeOutCubic,
  });
  final int index;
  final Widget child;
  final Duration baseDuration;
  final double offsetDistance;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(
        milliseconds: baseDuration.inMilliseconds + (index * 80),
      ),
      curve: curve,
      tween: Tween<double>(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, offsetDistance * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
