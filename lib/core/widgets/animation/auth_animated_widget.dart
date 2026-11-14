import 'package:flutter/material.dart';

import 'staggered_fade_slide_animation.dart';

export 'staggered_fade_slide_animation.dart';

/// Backward-compatible alias/wrapper for [StaggeredFadeSlideAnimation].
class AuthAnimatedWidget extends StatelessWidget {
  const AuthAnimatedWidget({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return StaggeredFadeSlideAnimation(
      index: index,
      baseDuration: const Duration(milliseconds: 400),
      offsetDistance: 30.0,
      child: child,
    );
  }
}
