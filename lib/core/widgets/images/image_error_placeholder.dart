import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:serv5_hub/core/utils/extensions/context_extension.dart';

class ImageErrorPlaceholder extends StatelessWidget {
  const ImageErrorPlaceholder({
    super.key,
    required this.shape,
    this.height,
    this.width,
    this.borderRadius,
    this.icon,
    this.iconSize,
  });
  final BoxShape shape;
  final double? height;
  final double? width;
  final double? borderRadius;
  final IconData? icon;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final double? effectiveHeight = height == double.infinity
        ? double.infinity
        : height?.h;
    final double? effectiveWidth = width == double.infinity
        ? double.infinity
        : width?.w;
    final double effectiveIconSize =
        iconSize?.sp ?? ((height != null && height! < 50) ? 18.sp : 24.sp);

    return Container(
      height: effectiveHeight,
      width: effectiveWidth,
      decoration: BoxDecoration(
        color: context.customColors.disabledColor.withValues(alpha: 0.05),
        shape: shape,
        borderRadius: shape == BoxShape.rectangle
            ? BorderRadius.circular(borderRadius?.r ?? 12.r)
            : null,
      ),
      alignment: Alignment.center,
      child: Icon(
        icon ?? Icons.broken_image_outlined,
        color: context.customColors.disabledColor,
        size: effectiveIconSize,
      ),
    );
  }
}
