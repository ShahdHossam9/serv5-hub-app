import 'package:animated_theme_switcher_plus/animated_theme_switcher_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_theme.dart';
import 'app_theme_mode.dart';

/// Applies theme changes emitted by ThemeCubit to the animated theme tree.
class ThemeChangeCoordinator extends StatefulWidget {
  const ThemeChangeCoordinator({
    super.key,
    required this.mode,
    required this.locale,
    required this.child,
    this.resolveTransitionOffset,
  });

  final AppThemeMode mode;
  final Locale locale;
  final Widget child;
  final Offset? Function()? resolveTransitionOffset;

  @override
  State<ThemeChangeCoordinator> createState() => _ThemeChangeCoordinatorState();
}

class _ThemeChangeCoordinatorState extends State<ThemeChangeCoordinator> {
  String? _signature;

  ThemeData? _pendingTheme;
  Offset? _pendingOrigin;

  bool _animating = false;

  bool _changeScheduled = false;
  Brightness? _scheduledBrightness;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant ThemeChangeCoordinator oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final Brightness platform = MediaQuery.platformBrightnessOf(context);
    final String signature = _signatureFor(platform);

    if (signature == _signature) return;

    final bool isInitialSync = _signature == null;
    _signature = signature;

    SystemChrome.setSystemUIOverlayStyle(
      AppTheme.overlayStyleFor(widget.mode, platform),
    );

    if (isInitialSync) return;

    _scheduleThemeChange(platform);
  }

  void _scheduleThemeChange(Brightness platform) {
    _scheduledBrightness = platform;

    if (_changeScheduled) return;

    _changeScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _changeScheduled = false;
      if (!mounted) return;

      final Brightness brightness =
          _scheduledBrightness ?? MediaQuery.platformBrightnessOf(context);
      _scheduledBrightness = null;
      _requestThemeChange(brightness);
    });
  }

  String _signatureFor(Brightness platform) {
    return '${widget.mode.storageValue}|'
        '${widget.locale}|'
        '${widget.mode.resolvedIsDark(platform)}';
  }

  void _requestThemeChange(Brightness platform) {
    final ThemeData theme = AppTheme.themeFor(
      widget.mode,
      platform,
      widget.locale,
    );

    final Offset? origin = widget.resolveTransitionOffset?.call();

    if (_animating) {
      _pendingTheme = theme;
      _pendingOrigin = origin;
      return;
    }

    _startAnimation(theme, origin);
  }

  void _startAnimation(ThemeData theme, Offset? globalOrigin) {
    _animating = true;

    final ThemeSwitcherState switcher = ThemeSwitcher.of(context);
    final ThemeModel model = ThemeModelInheritedNotifier.of(context);

    final Offset? origin = globalOrigin == null
        ? null
        : _toSwitcherCoordinates(switcher, globalOrigin);

    final bool isReversed =
        theme.brightness == Brightness.light &&
        model.theme.brightness == Brightness.dark;

    switcher.changeTheme(
      theme: theme,
      offset: origin,
      isReversed: isReversed,
      onAnimationFinish: () {
        if (!mounted) return;

        model.oldTheme = model.theme;

        _animating = false;

        final ThemeData? pendingTheme = _pendingTheme;
        final Offset? pendingOrigin = _pendingOrigin;

        _pendingTheme = null;
        _pendingOrigin = null;

        if (pendingTheme != null) {
          _startAnimation(pendingTheme, pendingOrigin);
        }
      },
    );
  }

  Offset? _toSwitcherCoordinates(
    ThemeSwitcherState switcher,
    Offset globalOffset,
  ) {
    final RenderObject? renderObject = switcher.context.findRenderObject();

    if (renderObject is RenderBox && renderObject.hasSize) {
      return globalOffset - renderObject.localToGlobal(Offset.zero);
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
