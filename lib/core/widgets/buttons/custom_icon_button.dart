import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:serv5_hub/core/utils/extensions/context_extension.dart';

class CustomIconButton extends StatelessWidget {
  const CustomIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.color,
    this.size,
    this.padding,
  });
  final IconData icon;
  final VoidCallback onPressed;
  final Color? color;
  final double? size;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      padding: padding ?? EdgeInsets.zero,
      constraints: const BoxConstraints(),
      splashRadius: 24.r,
      icon: Icon(
        icon,
        color: color ?? context.customColors.primary,
        size: size?.sp ?? 24.sp,
      ),
    );
  }
}
