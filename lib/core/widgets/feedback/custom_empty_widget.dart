import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:serv5_hub/core/utils/extensions/context_extension.dart';
import 'package:serv5_hub/core/widgets/custom_text.dart';
import 'package:serv5_hub/core/widgets/feedback/retry_button.dart';

class CustomEmptyWidget extends StatelessWidget {
  const CustomEmptyWidget({
    super.key,
    this.title,
    this.subtitle,
    this.icon,
    this.onRetry,
  });
  final String? title;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon ?? Icons.inbox_outlined,
              size: 80.sp,
              color: context.customColors.disabledColor,
            ),
            SizedBox(height: 16.h),
            CustomText(
              text: title ?? 'noDataFound'.tr(),
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              textColor: context.customColors.textPrimary,
            ),
            if (subtitle != null) ...[
              SizedBox(height: 8.h),
              CustomText(
                text: subtitle!,
                fontSize: 14.sp,
                textColor: context.customColors.textSecondary,
                textAlign: TextAlign.center,
              ),
            ],
            if (onRetry != null) ...[
              SizedBox(height: 24.h),
              RetryButton(onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}
