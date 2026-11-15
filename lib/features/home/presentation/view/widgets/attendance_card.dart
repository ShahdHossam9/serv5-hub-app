import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/theming/app_colors_extension.dart';
import '../../../../../core/theming/font_styles.dart';

class AttendanceCard extends StatelessWidget {
  const AttendanceCard({
    required this.isCheckedIn,
    required this.workingDuration,
    required this.onAttendancePressed,
    super.key,
  });

  final bool isCheckedIn;
  final Duration workingDuration;
  final VoidCallback onAttendancePressed;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;
    final String elapsed = _formatDuration(workingDuration);

    return ClipRRect(
      borderRadius: BorderRadius.circular(22.r),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(color: colors.brandNavy),
            ),
          ),
          Positioned(
            top: -148.r,
            right: -80.r,
            child: _DecorativeRing(
              size: 300.r,
              color: colors.surface.withValues(alpha: 0.035),
            ),
          ),
          Positioned(
            top: -122.r,
            right: -54.r,
            child: _DecorativeRing(
              size: 248.r,
              color: colors.surface.withValues(alpha: 0.045),
            ),
          ),
          Positioned(
            top: -96.r,
            right: -28.r,
            child: _DecorativeRing(
              size: 196.r,
              color: colors.surface.withValues(alpha: 0.07),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 8.r,
                      height: 8.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCheckedIn ? colors.success : colors.secondary,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      (isCheckedIn ? 'home.workingNow' : 'home.notCheckedIn')
                          .tr(),
                      style: FontStyles.sansBold(
                        context,
                        fontSize: 15.sp,
                        color: colors.surface,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  (isCheckedIn
                          ? 'home.checkedInAt'
                          : 'home.scheduledStartMessage')
                      .tr(),
                  style: FontStyles.sansRegular(
                    context,
                    fontSize: 13.sp,
                    color: colors.surface.withValues(alpha: 0.88),
                    height: 1.45,
                  ),
                ),
                SizedBox(height: 24.h),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    isCheckedIn ? elapsed : '09:00',
                    key: const ValueKey<String>('attendance-clock'),
                    style: FontStyles.sansBold(
                      context,
                      fontSize: 53.sp,
                      color: colors.surface,
                      height: 1,
                      letterSpacing: -1.5,
                    ),
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  (isCheckedIn ? 'home.liveWorkingHours' : 'home.scheduleStart')
                      .tr(),
                  style: FontStyles.sansRegular(
                    context,
                    fontSize: 14.sp,
                    color: colors.surface.withValues(alpha: 0.88),
                  ),
                ),
                SizedBox(height: 18.h),
                SizedBox(
                  width: double.infinity,
                  height: 52.h,
                  child: ElevatedButton.icon(
                    key: const ValueKey<String>('attendance-action'),
                    onPressed: onAttendancePressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isCheckedIn
                          ? colors.secondary
                          : colors.primary,
                      foregroundColor: colors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    icon: Icon(
                      isCheckedIn
                          ? Icons.logout_rounded
                          : Icons.location_on_outlined,
                      size: 18.r,
                    ),
                    label: Text(
                      (isCheckedIn ? 'home.checkOut' : 'home.checkIn').tr(),
                      style: FontStyles.sansSemiBold(
                        context,
                        fontSize: 15.sp,
                        color: colors.surface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final int hours = duration.inHours;
    final int minutes = duration.inMinutes.remainder(60);
    final int seconds = duration.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
}

class _DecorativeRing extends StatelessWidget {
  const _DecorativeRing({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: color, width: 24.r),
    ),
  );
}
