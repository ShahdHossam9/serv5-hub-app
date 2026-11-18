import 'package:animated_theme_switcher_plus/animated_theme_switcher_plus.dart';
import 'package:flutter/material.dart';

class ThemeRevealArea extends StatelessWidget {
  const ThemeRevealArea({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeModel model = ThemeModelInheritedNotifier.of(context);
    final ThemeData? oldTheme = model.oldTheme;

    if (!model.isAnimating && oldTheme != null && oldTheme != model.theme) {
      return Material(
        child: Theme(data: oldTheme, child: child),
      );
    }

    return ThemeSwitchingArea(child: child);
  }
}
