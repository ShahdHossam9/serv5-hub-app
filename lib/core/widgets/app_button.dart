import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../theming/app_colors_extension.dart';

enum AppButtonVariant { primary, outlined, text }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.onPressed,
    this.label,
    this.child,
    this.leadingIcon,
    this.trailingIcon,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.expand = true,
    this.height,
    this.padding,
    this.borderRadius,
    this.textStyle,
    this.backgroundColor,
    this.foregroundColor,
    this.disabledBackgroundColor,
    this.disabledForegroundColor,
  }) : assert(
         (label != null) != (child != null),
         'Provide either label or child.',
       ),
       assert(
         child == null || (leadingIcon == null && trailingIcon == null),
         'Icons can only be used with label.',
       );
  final VoidCallback? onPressed;
  final String? label;
  final Widget? child;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool expand;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final TextStyle? textStyle;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? disabledBackgroundColor;
  final Color? disabledForegroundColor;

  @override
  Widget build(BuildContext context) {
    final BorderRadius resolvedBorderRadius =
        borderRadius ?? BorderRadius.circular(13.r);
    final EdgeInsetsGeometry resolvedPadding =
        padding ?? EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h);
    final Color enabledForeground =
        foregroundColor ?? _defaultForeground(context);
    final Color disabledForeground =
        disabledForegroundColor ?? context.colors.inkSoft;
    final bool enabled = onPressed != null && !isLoading;

    final Widget button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor ?? context.colors.lapis,
          foregroundColor: enabledForeground,
          disabledBackgroundColor:
              disabledBackgroundColor ?? context.colors.parchmentDeep,
          disabledForegroundColor: disabledForeground,
          elevation: 2,
          shadowColor: context.colors.lapisDeep.withValues(alpha: 0.25),
          minimumSize: Size.zero,
          padding: resolvedPadding,
          shape: RoundedRectangleBorder(borderRadius: resolvedBorderRadius),
        ),
        child: _buildContent(context, enabledForeground),
      ),
      AppButtonVariant.outlined => OutlinedButton(
        onPressed: enabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: enabledForeground,
          disabledForegroundColor: disabledForeground,
          minimumSize: Size.zero,
          padding: resolvedPadding,
          side: BorderSide(
            color: enabled
                ? (foregroundColor ?? context.colors.gold)
                : context.colors.parchmentDeep,
            width: 1.2.r,
          ),
          shape: RoundedRectangleBorder(borderRadius: resolvedBorderRadius),
        ),
        child: _buildContent(context, enabledForeground),
      ),
      AppButtonVariant.text => TextButton(
        onPressed: enabled ? onPressed : null,
        style: TextButton.styleFrom(
          foregroundColor: enabledForeground,
          disabledForegroundColor: disabledForeground,
          minimumSize: Size.zero,
          padding: resolvedPadding,
          shape: RoundedRectangleBorder(borderRadius: resolvedBorderRadius),
        ),
        child: _buildContent(context, enabledForeground),
      ),
    };

    return SizedBox(
      width: expand ? double.infinity : null,
      height: height ?? (variant == AppButtonVariant.text ? null : 52.h),
      child: button,
    );
  }

  Widget _buildContent(BuildContext context, Color foreground) {
    if (isLoading) {
      return SizedBox(
        width: 19.r,
        height: 19.r,
        child: CircularProgressIndicator(strokeWidth: 2.r, color: foreground),
      );
    }

    if (child != null) return child!;

    final Widget text = Text(label!, style: textStyle);
    if (leadingIcon == null && trailingIcon == null) return text;

    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: Directionality.of(context),
      children: <Widget>[
        ?leadingIcon,
        if (leadingIcon != null) SizedBox(width: 8.w),
        text,
        if (trailingIcon != null) SizedBox(width: 8.w),
        ?trailingIcon,
      ],
    );
  }

  Color _defaultForeground(BuildContext context) {
    return switch (variant) {
      AppButtonVariant.primary => context.colors.parchmentLight,
      AppButtonVariant.outlined => context.colors.gold,
      AppButtonVariant.text => context.colors.inkSoft,
    };
  }
}
