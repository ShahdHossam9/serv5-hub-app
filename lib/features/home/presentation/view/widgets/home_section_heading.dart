import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/theming/app_colors_extension.dart';
import '../../../../../core/theming/font_styles.dart';

class HomeSectionHeading extends StatelessWidget {
  const HomeSectionHeading({required this.title, this.trailing, super.key});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: FontStyles.sansBold(
              context,
              fontSize: 18.sp,
              color: colors.onBackground,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: FontStyles.sansBold(
              context,
              fontSize: 14.sp,
              color: colors.primary,
            ),
          ),
      ],
    );
  }
}
