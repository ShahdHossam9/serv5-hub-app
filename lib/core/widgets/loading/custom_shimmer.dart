import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:serv5_hub/core/theming/app_colors_extension.dart';
import 'package:shimmer/shimmer.dart';

class CustomShimmer extends StatelessWidget {
  const CustomShimmer({
    super.key,
    this.height,
    this.width,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
    this.baseColor,
    this.highlightColor,
  });

  const CustomShimmer.circle({
    super.key,
    this.height,
    this.width,
    this.baseColor,
    this.highlightColor,
  }) : borderRadius = null,
       shape = BoxShape.circle;

  final double? height;
  final double? width;
  final double? borderRadius;
  final BoxShape shape;
  final Color? baseColor;
  final Color? highlightColor;

  static Color resolveBaseColor(BuildContext context, [Color? override]) {
    if (override != null) return override;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return context.colors.lapis.withValues(alpha: isDark ? 0.28 : 0.14);
  }

  static Color resolveHighlightColor(BuildContext context, [Color? override]) {
    if (override != null) return override;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark
        ? context.colors.lapis.withValues(alpha: 0.46)
        : context.colors.parchmentLight;
  }

  static Widget wrap({
    required BuildContext context,
    required Widget child,
    Color? baseColor,
    Color? highlightColor,
  }) {
    return Shimmer.fromColors(
      baseColor: resolveBaseColor(context, baseColor),
      highlightColor: resolveHighlightColor(context, highlightColor),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color base = resolveBaseColor(context, baseColor);
    final Color highlight = resolveHighlightColor(context, highlightColor);

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: base,
          shape: shape,
          borderRadius: shape == BoxShape.rectangle
              ? BorderRadius.circular(borderRadius ?? 4.r)
              : null,
        ),
      ),
    );
  }
}
