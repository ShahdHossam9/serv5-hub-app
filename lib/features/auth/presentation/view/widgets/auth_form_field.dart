import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:serv5_hub/core/theming/app_colors_extension.dart';
import 'package:serv5_hub/core/theming/font_styles.dart';

class AuthLabel extends StatelessWidget {
  const AuthLabel({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: FontStyles.sansBold(
        context,
        fontSize: 11.sp,
        color: context.colors.textSecondary,
      ),
    );
  }
}

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    required this.hint,
    this.controller,
    this.obscureText = false,
    this.onToggleVisibility,
    super.key,
  });

  final String hint;
  final TextEditingController? controller;
  final bool obscureText;
  final VoidCallback? onToggleVisibility;

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(color: context.colors.border),
    );
    return TextField(
      controller: controller,
      obscureText: obscureText,
      textDirection: TextDirection.ltr,
      style: FontStyles.sansRegular(
        context,
        fontSize: 13.sp,
        color: context.colors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: FontStyles.sansRegular(
          context,
          fontSize: 13.sp,
          color: context.colors.textSecondary,
        ),
        suffixIcon: onToggleVisibility == null
            ? null
            : TextButton(
                onPressed: onToggleVisibility,
                child: Text(
                  obscureText ? 'login.show'.tr() : 'login.hide'.tr(),
                  style: FontStyles.sansBold(
                    context,
                    fontSize: 12.sp,
                    color: context.colors.primary,
                  ),
                ),
              ),
        contentPadding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 18.h),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: context.colors.primary, width: 1.5.r),
        ),
      ),
    );
  }
}
