import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:serv5_hub/core/theming/app_colors_extension.dart';
import 'package:serv5_hub/core/theming/font_styles.dart';

class AuthNotice extends StatelessWidget {
  const AuthNotice({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: context.colors.aiTint,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        text,
        style: FontStyles.sansRegular(
          context,
          fontSize: 12.sp,
          color: context.colors.aiAccent,
          height: 1.45,
        ),
      ),
    );
  }
}
