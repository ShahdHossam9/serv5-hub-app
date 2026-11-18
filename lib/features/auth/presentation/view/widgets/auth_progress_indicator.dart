import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:serv5_hub/core/theming/app_colors_extension.dart';

class AuthProgressIndicator extends StatelessWidget {
  const AuthProgressIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 26.w,
      height: 26.w,
      child: CircularProgressIndicator(
        strokeWidth: 3.r,
        valueColor: AlwaysStoppedAnimation<Color>(context.colors.primary),
        backgroundColor: context.colors.progressTrack,
      ),
    );
  }
}
