import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:serv5_hub/core/utils/extensions/context_extension.dart';
import 'package:serv5_hub/core/widgets/buttons/custom_button.dart';
import 'package:serv5_hub/core/widgets/buttons/custom_outline_button.dart';

class CustomConfirmationDialog extends StatelessWidget {
  const CustomConfirmationDialog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.confirmText,
    required this.cancelText,
    required this.onConfirm,
    this.onCancel,
    this.icon = Icons.warning_amber_rounded,
    this.iconColor,
    this.confirmColor,
    this.isLoading = false,
    this.popOnConfirm = true,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final Color? iconColor;
  final String confirmText;
  final String cancelText;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;
  final Color? confirmColor;
  final bool isLoading;
  final bool popOnConfirm;

  @override
  Widget build(BuildContext context) {
    final defaultColor = iconColor ?? context.customColors.primary;
    final cColor = confirmColor ?? context.customColors.primary;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      backgroundColor: context.customColors.surface,
      elevation: 8,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                color: defaultColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48.r, color: defaultColor),
            ),
            context.gapH(24),
            Text(
              title,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: context.customColors.textPrimary,
                fontFamily: 'Cairo',
              ),
              textAlign: TextAlign.center,
            ),
            context.gapH(12),
            Text(
              subtitle,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.customColors.textSecondary,
                fontFamily: 'Cairo',
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            context.gapH(32),
            Row(
              children: [
                Expanded(
                  child: CustomOutlinedButton(
                    buttonName: cancelText,
                    borderColor: context.customColors.textSecondary,
                    textStyle: context.textTheme.titleMedium?.copyWith(
                      color: context.customColors.textSecondary,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      if (onCancel != null) {
                        onCancel!();
                      }
                    },
                  ),
                ),
                context.gapW(16),
                Expanded(
                  child: CustomButton(
                    buttonName: confirmText,
                    backgroundColor: cColor,
                    isLoading: isLoading,
                    onPressed: () {
                      if (popOnConfirm) {
                        Navigator.pop(context);
                      }
                      onConfirm();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
