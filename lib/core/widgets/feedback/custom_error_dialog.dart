import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:serv5_hub/core/utils/extensions/context_extension.dart';
import 'package:serv5_hub/core/widgets/buttons/custom_text_button.dart';
import 'package:serv5_hub/core/widgets/feedback/error_icon.dart';
import 'package:serv5_hub/core/widgets/feedback/error_text.dart';

class CustomErrorDialog extends StatelessWidget {
  const CustomErrorDialog({
    super.key,
    required this.errorMessage,
    this.onRetry,
  });
  final String errorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      backgroundColor: context.customColors.surfaceElevated,
      contentPadding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 10.h),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ErrorIcon(),
          context.gapH(16),
          ErrorText(message: errorMessage),
        ],
      ),
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomTextButton(
              text: 'close'.tr(),
              onPressed: () => Navigator.pop(context),
              color: context.customColors.textSecondary,
            ),
            if (onRetry != null) ...[
              context.gapW(8),
              CustomTextButton(
                text: 'Retry'.tr(),
                onPressed: () {
                  Navigator.pop(context);
                  onRetry!();
                },
                color: context.customColors.error,
              ),
            ],
          ],
        ),
      ],
    );
  }
}
