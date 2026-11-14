import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:serv5_hub/core/theming/app_colors_extension.dart';
import 'package:serv5_hub/core/theming/font_styles.dart';

/// Localized dialog displayed when a guest attempts an operation requiring authentication.
class LoginRequiredDialog {
  static bool _isShowing = false;

  /// Shows the login required dialog if not already visible.
  static Future<bool?> show(
    BuildContext context, {
    String? title,
    String? message,
    VoidCallback? onLogin,
    VoidCallback? onCancel,
  }) async {
    if (_isShowing) return null;
    _isShowing = true;

    try {
      return await showDialog<bool>(
        context: context,
        barrierDismissible: true,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            backgroundColor: context.colors.parchment,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
              side: BorderSide(
                color: context.colors.gold.withValues(alpha: 0.35),
                width: 1.2,
              ),
            ),
            title: Row(
              children: <Widget>[
                Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    color: context.colors.gold.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lock_outline_rounded,
                    color: context.colors.gold,
                    size: 22.sp,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    title ?? 'loginRequiredTitle'.tr(),
                    style: TextStyle(
                      fontFamily: FontStyles.kufi,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: context.colors.lapis,
                    ),
                  ),
                ),
              ],
            ),
            content: Text(
              message ?? 'loginRequiredMessage'.tr(),
              style: TextStyle(
                fontFamily: FontStyles.kufi,
                fontSize: 15.sp,
                height: 1.5,
                color: context.colors.textPrimary,
              ),
            ),
            actionsPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 12.h,
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(false);
                  onCancel?.call();
                },
                child: Text(
                  'cancel'.tr(),
                  style: TextStyle(
                    fontFamily: FontStyles.kufi,
                    color: context.colors.textSecondary,
                    fontSize: 14.sp,
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.lapis,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(
                    horizontal: 18.w,
                    vertical: 8.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                onPressed: () {
                  Navigator.of(dialogContext).pop(true);
                  if (onLogin != null) {
                    onLogin();
                  } else if (context.mounted) {}
                },
                child: Text(
                  'loginTitle'.tr(),
                  style: TextStyle(
                    fontFamily: FontStyles.kufi,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      );
    } finally {
      _isShowing = false;
    }
  }
}
