import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:serv5_hub/core/theming/font_styles.dart';

class AuthNotice extends StatelessWidget {
  const AuthNotice({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF0EDF7),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        text,
        style: FontStyles.sansRegular(
          context,
          fontSize: 12.sp,
          color: AppColors.aiAccent,
          height: 1.45,
        ),
      ),
    );
  }
}
