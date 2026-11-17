// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

// import '../../../../../core/theming/app_colors_extension.dart';
// import '../../../../../core/theming/font_styles.dart';
// import 'attendance_formatters.dart';

// class AttendanceCard extends StatelessWidget {
//   const AttendanceCard({
//     required this.isCheckedIn,
//     required this.isCheckedOut,
//     required this.isLoading,
//     required this.loadingLabelKey,
//     required this.canTakeAction,
//     required this.workingDuration,
//     required this.onAttendancePressed,
//     this.checkInTime,
//     this.checkOutTime,
//     this.branchName,
//     super.key,
//   });

//   final bool isCheckedIn;
//   final bool isCheckedOut;
//   final bool isLoading;
//   final String loadingLabelKey;
//   final bool canTakeAction;
//   final Duration workingDuration;
//   final VoidCallback onAttendancePressed;
//   final DateTime? checkInTime;
//   final DateTime? checkOutTime;
//   final String? branchName;

//   @override
//   Widget build(BuildContext context) {
//     final AppColorsExtension colors = context.colors;
//     final String elapsed = _formatDuration(workingDuration);
//     final String checkedInSubtitle = <String>[
//       'home.checkedInAt'.tr(
//         namedArgs: <String, String>{
//           'time': checkInTime == null
//               ? '--'
//               : formatAttendanceTime(checkInTime!),
//         },
//       ),
//       if (branchName != null && branchName!.trim().isNotEmpty) branchName!,
//     ].join(' · ');
//     final String checkedOutSubtitle = <String>[
//       'home.checkedInAt'.tr(
//         namedArgs: <String, String>{
//           'time': checkInTime == null
//               ? '--'
//               : formatAttendanceTime(checkInTime!),
//         },
//       ),
//       if (checkOutTime != null)
//         'home.checkedOutAt'.tr(
//           namedArgs: <String, String>{
//             'time': formatAttendanceTime(checkOutTime!),
//           },
//         ),
//     ].join(' · ');

//     return ClipRRect(
//       borderRadius: BorderRadius.circular(22.r),
//       child: Stack(
//         children: <Widget>[
//           Positioned.fill(
//             child: DecoratedBox(
//               decoration: BoxDecoration(color: colors.brandNavy),
//             ),
//           ),
//           Positioned(
//             top: -148.r,
//             right: -80.r,
//             child: _DecorativeRing(
//               size: 300.r,
//               color: colors.surface.withValues(alpha: 0.035),
//             ),
//           ),
//           Positioned(
//             top: -122.r,
//             right: -54.r,
//             child: _DecorativeRing(
//               size: 248.r,
//               color: colors.surface.withValues(alpha: 0.045),
//             ),
//           ),
//           Positioned(
//             top: -96.r,
//             right: -28.r,
//             child: _DecorativeRing(
//               size: 196.r,
//               color: colors.surface.withValues(alpha: 0.07),
//             ),
//           ),
//           Padding(
//             padding: EdgeInsets.all(20.w),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: <Widget>[
//                 Row(
//                   children: <Widget>[
//                     Container(
//                       width: 8.r,
//                       height: 8.r,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: isCheckedIn ? colors.success : colors.secondary,
//                       ),
//                     ),
//                     SizedBox(width: 8.w),
//                     Text(
//                       (isCheckedIn
//                               ? 'home.workingNow'
//                               : isCheckedOut
//                               ? 'home.checkedOut'
//                               : 'home.notCheckedIn')
//                           .tr(),
//                       style: FontStyles.sansBold(
//                         context,
//                         fontSize: 15.sp,
//                         color: colors.surface,
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 8.h),
//                 Text(
//                   isCheckedIn
//                       ? checkedInSubtitle
//                       : isCheckedOut
//                       ? checkedOutSubtitle
//                       : 'home.scheduledStartMessage'.tr(),
//                   style: FontStyles.sansRegular(
//                     context,
//                     fontSize: 13.sp,
//                     color: colors.surface.withValues(alpha: 0.88),
//                     height: 1.45,
//                   ),
//                 ),
//                 SizedBox(height: 24.h),
//                 FittedBox(
//                   fit: BoxFit.scaleDown,
//                   alignment: AlignmentDirectional.centerStart,
//                   child: Text(
//                     isCheckedIn || isCheckedOut ? elapsed : '09:00',
//                     key: const ValueKey<String>('attendance-clock'),
//                     style: FontStyles.sansBold(
//                       context,
//                       fontSize: 53.sp,
//                       color: colors.surface,
//                       height: 1,
//                       letterSpacing: -1.5,
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 6.h),
//                 Text(
//                   (isCheckedIn
//                           ? 'home.liveWorkingHours'
//                           : isCheckedOut
//                           ? 'attendance.totalWorkingHours'
//                           : 'home.scheduleStart')
//                       .tr(),
//                   style: FontStyles.sansRegular(
//                     context,
//                     fontSize: 14.sp,
//                     color: colors.surface.withValues(alpha: 0.88),
//                   ),
//                 ),
//                 SizedBox(height: 18.h),
//                 if (!isCheckedOut)
//                   SizedBox(
//                     width: double.infinity,
//                     height: 52.h,
//                     child: ElevatedButton.icon(
//                       key: const ValueKey<String>('attendance-action'),
//                       onPressed: !canTakeAction || isLoading
//                           ? null
//                           : onAttendancePressed,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: isCheckedIn
//                             ? colors.secondary
//                             : colors.primary,
//                         foregroundColor: colors.surface,
//                         disabledBackgroundColor: isCheckedIn
//                             ? colors.secondary
//                             : colors.primary,
//                         disabledForegroundColor: colors.surface,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(16.r),
//                         ),
//                       ),
//                       icon: isLoading
//                           ? SizedBox(
//                               width: 18.r,
//                               height: 18.r,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2.r,
//                                 color: colors.surface,
//                               ),
//                             )
//                           : Icon(
//                               isCheckedIn
//                                   ? Icons.logout_rounded
//                                   : Icons.location_on_outlined,
//                               size: 18.r,
//                             ),
//                       label: Text(
//                         (isLoading
//                                 ? loadingLabelKey
//                                 : isCheckedIn
//                                 ? 'home.checkOut'
//                                 : 'home.checkIn')
//                             .tr(),
//                         style: FontStyles.sansSemiBold(
//                           context,
//                           fontSize: 15.sp,
//                           color: colors.surface,
//                         ),
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   String _formatDuration(Duration duration) {
//     final int hours = duration.inHours;
//     final int minutes = duration.inMinutes.remainder(60);
//     final int seconds = duration.inSeconds.remainder(60);
//     return '${hours.toString().padLeft(2, '0')}:'
//         '${minutes.toString().padLeft(2, '0')}:'
//         '${seconds.toString().padLeft(2, '0')}';
//   }
// }

// class _DecorativeRing extends StatelessWidget {
//   const _DecorativeRing({required this.size, required this.color});

//   final double size;
//   final Color color;

//   @override
//   Widget build(BuildContext context) => Container(
//     width: size,
//     height: size,
//     decoration: BoxDecoration(
//       shape: BoxShape.circle,
//       border: Border.all(color: color, width: 24.r),
//     ),
//   );
// }
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/theming/app_colors_extension.dart';
import '../../../../../core/theming/font_styles.dart';
import 'attendance_formatters.dart';

class AttendanceCard extends StatefulWidget {
  const AttendanceCard({
    required this.isCheckedIn,
    required this.isCheckedOut,
    required this.isLoading,
    required this.loadingLabelKey,
    required this.canTakeAction,
    required this.workingDuration,
    required this.onAttendancePressed,
    this.checkInTime,
    this.checkOutTime,
    this.branchName,
    super.key,
  });

  final bool isCheckedIn;
  final bool isCheckedOut;
  final bool isLoading;
  final String loadingLabelKey;
  final bool canTakeAction;
  final Duration workingDuration;
  final VoidCallback onAttendancePressed;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String? branchName;

  @override
  State<AttendanceCard> createState() => _AttendanceCardState();
}

class _AttendanceCardState extends State<AttendanceCard> {
  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    // العداد يبدأ من صفر قبل تسجيل الحضور
    // وبعد Check In يعرض مدة العمل القادمة من Bloc
    final String elapsed = widget.isCheckedIn || widget.isCheckedOut
        ? _formatDuration(widget.workingDuration)
        : '00:00:00';

    // النص الفرعي لحالة Check In
    final String checkedInSubtitle = <String>[
      'home.checkedInAt'.tr(
        namedArgs: <String, String>{
          'time': widget.checkInTime == null
              ? '--'
              : formatAttendanceTime(widget.checkInTime!),
        },
      ),
      if (widget.branchName != null && widget.branchName!.trim().isNotEmpty)
        widget.branchName!,
    ].join(' · ');

    // النص الفرعي لحالة Check Out
    final String checkedOutSubtitle = <String>[
      'home.checkedInAt'.tr(
        namedArgs: <String, String>{
          'time': widget.checkInTime == null
              ? '--'
              : formatAttendanceTime(widget.checkInTime!),
        },
      ),
      if (widget.checkOutTime != null)
        'home.checkedOutAt'.tr(
          namedArgs: <String, String>{
            'time': formatAttendanceTime(widget.checkOutTime!),
          },
        ),
    ].join(' · ');

    return ClipRRect(
      borderRadius: BorderRadius.circular(22.r),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(color: colors.brandNavy),
            ),
          ),

          // الدوائر الزخرفية
          Positioned(
            top: -148.r,
            right: -80.r,
            child: _DecorativeRing(
              size: 300.r,
              color: colors.surface.withValues(alpha: 0.08),
              strokeWidth: 1.5.r,
            ),
          ),
          Positioned(
            top: -122.r,
            right: -54.r,
            child: _DecorativeRing(
              size: 248.r,
              color: colors.surface.withValues(alpha: 0.1),
              strokeWidth: 1.5.r,
            ),
          ),
          Positioned(
            top: -96.r,
            right: -28.r,
            child: _DecorativeRing(
              size: 196.r,
              color: colors.surface.withValues(alpha: 0.15),
              strokeWidth: 1.5.r,
            ),
          ),

          Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // حالة الحضور
                Row(
                  children: <Widget>[
                    Container(
                      width: 8.r,
                      height: 8.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.isCheckedIn
                            ? colors.success
                            : colors.secondary,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      (widget.isCheckedIn
                              ? 'home.workingNow'
                              : widget.isCheckedOut
                              ? 'home.checkedOut'
                              : 'home.notCheckedIn')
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

                // تفاصيل الحضور
                Text(
                  widget.isCheckedIn
                      ? checkedInSubtitle
                      : widget.isCheckedOut
                      ? checkedOutSubtitle
                      : 'home.scheduledStartMessage'.tr(),
                  style: FontStyles.sansRegular(
                    context,
                    fontSize: 13.sp,
                    color: colors.surface.withValues(alpha: 0.88),
                    height: 1.45,
                  ),
                ),

                SizedBox(height: 24.h),

                // عداد ساعات العمل
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    elapsed,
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

                // وصف العداد
                Text(
                  (widget.isCheckedIn
                          ? 'home.liveWorkingHours'
                          : widget.isCheckedOut
                          ? 'attendance.totalWorkingHours'
                          : 'home.currentTime')
                      .tr(),
                  style: FontStyles.sansRegular(
                    context,
                    fontSize: 14.sp,
                    color: colors.surface.withValues(alpha: 0.88),
                  ),
                ),

                SizedBox(height: 18.h),

                // زر الحضور والانصراف
                if (!widget.isCheckedOut)
                  SizedBox(
                    width: double.infinity,
                    height: 52.h,
                    child: ElevatedButton.icon(
                      key: const ValueKey<String>('attendance-action'),
                      onPressed: !widget.canTakeAction || widget.isLoading
                          ? null
                          : widget.onAttendancePressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.isCheckedIn
                            ? colors.secondary
                            : colors.primary,
                        foregroundColor: colors.surface,
                        disabledBackgroundColor: widget.isCheckedIn
                            ? colors.secondary
                            : colors.primary,
                        disabledForegroundColor: colors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                      ),
                      icon: widget.isLoading
                          ? SizedBox(
                              width: 18.r,
                              height: 18.r,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.r,
                                color: colors.surface,
                              ),
                            )
                          : Icon(
                              widget.isCheckedIn
                                  ? Icons.logout_rounded
                                  : Icons.location_on_outlined,
                              size: 18.r,
                            ),
                      label: Text(
                        (widget.isLoading
                                ? widget.loadingLabelKey
                                : widget.isCheckedIn
                                ? 'home.checkOut'
                                : 'home.checkIn')
                            .tr(),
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

  // تنسيق مدة العمل HH:MM:SS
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
  const _DecorativeRing({
    required this.size,
    required this.color,
    this.strokeWidth = 1.5,
  });

  final double size;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: color, width: strokeWidth),
    ),
  );
}
