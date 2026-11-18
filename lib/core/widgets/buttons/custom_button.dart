import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:serv5_hub/core/utils/extensions/context_extension.dart';
import 'package:serv5_hub/core/widgets/buttons/button_loading_indicator.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.buttonName,
    this.onPressed,
    this.height,
    this.width,
    this.radius,
    this.textStyle,
    this.backgroundColor,
    this.isLoading = false,
  });

  final String buttonName;
  final VoidCallback? onPressed;
  final double? height;
  final double? width;
  final double? radius;
  final TextStyle? textStyle;
  final Color? backgroundColor;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: height ?? 56.h,
        minWidth: width ?? double.infinity,
        maxWidth: width ?? double.infinity,
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? context.customColors.primary,
          foregroundColor: context.customColors.onPrimary,
          elevation: 0,
          shadowColor: (backgroundColor ?? context.customColors.primary)
              .withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius?.r ?? 12.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        ),
        child: isLoading
            ? ButtonLoadingIndicator(color: context.customColors.onPrimary)
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  buttonName,
                  style:
                      textStyle ??
                      context.textTheme.titleMedium?.copyWith(
                        color: context.customColors.onPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                      ),
                ),
              ),
      ),
    );
  }
}
