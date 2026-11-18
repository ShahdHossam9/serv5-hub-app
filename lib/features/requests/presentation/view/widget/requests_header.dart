import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import 'package:serv5_hub/core/theming/app_colors_extension.dart';
import 'package:serv5_hub/core/theming/font_styles.dart';

class RequestsHeader extends StatelessWidget {
  const RequestsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'requests.selfService'.tr(),
                style: FontStyles.sansSemiBold(
                  context,
                  fontSize: 14.sp,
                  color: colors.textSecondary,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'requests.title'.tr(),
                style: FontStyles.sansBold(
                  context,
                  fontSize: 30.sp,
                  color: colors.onBackground,
                ),
              ),
            ],
          ),
        ),
        // Material(
        //   color: colors.surface,
        //   borderRadius: BorderRadius.circular(18.r),
        //   child: InkWell(
        //     onTap: onAddRequest,
        //     borderRadius: BorderRadius.circular(18.r),
        //     child: Container(
        //       width: 60.w,
        //       height: 60.h,
        //       decoration: BoxDecoration(
        //         border: Border.all(color: colors.border, width: 1),
        //         borderRadius: BorderRadius.circular(18.r),
        //       ),
        //       child: Icon(
        //         Icons.add_rounded,
        //         size: 25.r,
        //         color: colors.textPrimary,
        //       ),
        //     ),
        //   ),
        // ),
      ],
    );
  }
}
