import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:serv5_hub/core/theming/font_styles.dart';

class AuthProgressIndicator extends StatelessWidget {
  const AuthProgressIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 26.w,
      height: 26.w,
      child: CircularProgressIndicator(
        strokeWidth: 3.r,
        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
        backgroundColor: const Color(0xFFDCE7F8),
      ),
    );
  }
}
