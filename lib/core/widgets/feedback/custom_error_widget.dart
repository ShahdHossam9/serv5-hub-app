import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:serv5_hub/core/di/service_locator.dart';
import 'package:serv5_hub/core/network/tocken_storage_service.dart';
import 'package:serv5_hub/core/utils/extensions/context_extension.dart';
import 'package:serv5_hub/core/widgets/feedback/error_back_button.dart';
import 'package:serv5_hub/core/widgets/feedback/error_icon.dart';
import 'package:serv5_hub/core/widgets/feedback/error_text.dart';
import 'package:serv5_hub/core/widgets/feedback/retry_button.dart';

class CustomErrorWidget extends StatelessWidget {
  const CustomErrorWidget({
    super.key,
    this.onRetry,
    this.onBackTap,
    this.errorMessage,
    this.hasBackButton = false,
  });
  final VoidCallback? onRetry;
  final VoidCallback? onBackTap;
  final String? errorMessage;
  final bool hasBackButton;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (hasBackButton) ErrorBackButton(onTap: onBackTap),

        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ErrorIcon(),
              SizedBox(height: 12.h),
              ErrorText(message: errorMessage ?? 'somethingWentWrong'.tr()),
              SizedBox(height: 20.h),
              FutureBuilder<bool>(
                future: getIt<TokenStorageService>().hasToken(),
                builder: (context, snapshot) {
                  final hasToken = snapshot.data ?? true;
                  if (!hasToken) {
                    return ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.customColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'login.signIn'.tr(),
                        style: context.textTheme.labelLarge?.copyWith(
                          color: context.customColors.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }
                  return RetryButton(onPressed: onRetry);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
