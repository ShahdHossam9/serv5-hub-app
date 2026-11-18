import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:serv5_hub/core/theming/app_colors_extension.dart';
import 'package:serv5_hub/core/theming/font_styles.dart';

class AuthBrand extends StatelessWidget {
  const AuthBrand({this.compact = false, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          width: 49.w,
          height: 49.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.colors.brandNavy,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Text(
            'S5',
            style: FontStyles.sansBold(
              context,
              fontSize: 18.sp,
              color: context.colors.onBrand,
              letterSpacing: -1,
            ),
          ),
        ),
        SizedBox(height: 15.h),
        Text(
          'serv5 hub',
          style: FontStyles.sansBold(
            context,
            fontSize: 22.sp,
            color: context.colors.onBackground,
            letterSpacing: -1.2,
          ),
        ),
      ],
    );
  }
}
