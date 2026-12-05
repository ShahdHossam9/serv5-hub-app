// Requests Header

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:serv5_hub/core/theming/app_colors_extension.dart';
import 'package:serv5_hub/core/theming/font_styles.dart';

class RequestsHeader extends StatelessWidget {
  const RequestsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            'requests.myRequests'.tr(),
            style: FontStyles.sansBold(
              context,
              fontSize: 19.sp,
              color: colors.onBackground,
            ),
          ),
        ),
        // InkWell(
        //   onTap: () {
        //     // Connect your filter screen or bottom sheet here.
        //   },
        //   borderRadius: BorderRadius.circular(8.r),
        //   child: Padding(
        //     padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 5.h),
        //     child: Text(
        //       'requests.filter'.tr(),
        //       style: FontStyles.sansSemiBold(
        //         context,
        //         fontSize: 14.sp,
        //         color: colors.primary,
        //       ),
        //     ),
        //   ),
        // ),
      ],
    );
  }
}
