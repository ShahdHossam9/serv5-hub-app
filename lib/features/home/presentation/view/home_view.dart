import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:serv5_hub/features/attendance/domain/entities/attendance_device_failure.dart';
import 'package:serv5_hub/features/attendance/domain/entities/attendance_entity.dart';
import 'package:serv5_hub/features/attendance/presentation/manager/check_in_cubit.dart';
import 'package:serv5_hub/features/attendance/presentation/manager/check_in_state.dart';
import 'package:serv5_hub/features/attendance/presentation/view/widgets/attendance_card.dart';
import 'package:serv5_hub/features/attendance/presentation/view/widgets/attendance_details_section.dart';
import 'package:serv5_hub/features/attendance/presentation/view/widgets/attendance_formatters.dart';

import '../../../../core/failure/failures.dart';
import '../../../../core/navigation/app_routes.dart';
import '../../../../core/navigation/navigation_context_extension.dart';
import '../../../../core/theming/app_colors_extension.dart';
import '../../../../core/theming/font_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../manager/home_cubit.dart';
import '../manager/home_state.dart';
import 'widgets/home_header.dart';
import 'widgets/priorities_section.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CheckInCubit, CheckInState>(
      listener: (BuildContext context, CheckInState checkInState) {
        if (checkInState is AttendanceLoaded) {
          context.read<HomeCubit>().recordAttendance(checkInState.attendance);
        } else if (checkInState is CheckInSuccess) {
          context.read<HomeCubit>().recordAttendance(
            checkInState.attendance,
            completedAction: checkInState.action,
          );
          final String message = checkInState.attendance.message?.trim() ?? '';
          final String fallbackMessage =
              checkInState.action == AttendanceAction.checkIn
              ? 'home.checkInSuccess'.tr()
              : 'home.checkOutSuccess'.tr();
          _showMessage(context, message.isEmpty ? fallbackMessage : message);
        } else if (checkInState is CheckInFailure) {
          _showMessage(context, _failureMessage(checkInState.failure));
        } else if (checkInState is AttendanceLoadFailure) {
          _showMessage(context, _failureMessage(checkInState.failure));
        }
      },
      builder: (BuildContext context, CheckInState checkInState) {
        return BlocBuilder<HomeCubit, HomeState>(
          builder: (BuildContext context, HomeState state) {
            final attendance = state.attendanceRecord;
            final bool canCheckOut = attendance?.canCheckOut ?? false;
            final String? checkoutMessage = state.isCheckedIn
                ? _checkoutMessage(attendance)
                : null;
            final bool isLoading =
                checkInState is AttendanceLoading ||
                checkInState is CheckInSubmitting ||
                checkInState is CheckInInitial;
            final bool isReady =
                checkInState is AttendanceLoaded ||
                checkInState is CheckInSuccess ||
                checkInState is CheckInFailure;
            final String loadingLabelKey = checkInState is CheckInSubmitting
                ? checkInState.action == AttendanceAction.checkIn
                      ? 'home.checkingIn'
                      : 'home.checkingOut'
                : 'home.loadingAttendance';

            return Scaffold(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              body: SafeArea(
                bottom: false,
                child: RefreshIndicator(
                  onRefresh: context.read<CheckInCubit>().loadTodayAttendance,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 20.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        HomeHeader(
                          userName: state.userName,
                          greetingPeriod: state.greetingPeriod,
                        ),
                        SizedBox(height: 12.h),
                        AttendanceCard(
                          isCheckedIn: state.isCheckedIn,
                          isCheckedOut: state.isCheckedOut,
                          isLoading: isLoading,
                          loadingLabelKey: loadingLabelKey,
                          canTakeAction: isReady,
                          workingDuration: state.workingDuration,
                          onAttendancePressed: () => _handleAttendancePressed(
                            context,
                            isCheckedIn: state.isCheckedIn,
                            canCheckOut: canCheckOut,
                            checkoutMessage: checkoutMessage,
                          ),
                          checkInTime: state.checkInTime,
                          checkOutTime: state.checkOutTime,
                          branchName: attendance?.branch?.name,
                        ),
                        SizedBox(height: 12.h),
                        AppButton(
                          borderRadius: BorderRadius.circular(14.r),
                          key: const ValueKey<String>('website-checkin-action'),
                          label: 'home.websiteCheckIn'.tr(),
                          leadingIcon: Icon(
                            Icons.language_rounded,
                            size: 20.r,
                            color: context.colors.gold,
                          ),
                          variant: AppButtonVariant.outlined,
                          height: 48.h,
                          textStyle: FontStyles.buttonText(
                            context,
                            color: context.colors.gold,
                          ),
                          onPressed: () => context.pushNamed(
                            AppRoutes.legacyWebsiteCheckInName,
                          ),
                        ),
                        if (checkInState is AttendanceLoadFailure)
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton.icon(
                              onPressed: context
                                  .read<CheckInCubit>()
                                  .loadTodayAttendance,
                              icon: const Icon(Icons.refresh_rounded),
                              label: Text('home.retryAttendance'.tr()),
                            ),
                          ),
                        SizedBox(height: 12.h),

                        SizedBox(height: 16.h),
                        AttendanceDetailsSection(
                          hasAttendance: state.hasAttendance,
                          isCheckedIn: state.isCheckedIn,
                          checkInTime: state.checkInTime,
                          checkOutTime: state.checkOutTime,
                          attendanceStatusLabel: attendance?.statusLabel,
                          delayMinutes: attendance?.delayMinutes,
                          // checkInDistanceMeters:
                          //     attendance?.checkInDistanceMeters,
                          checkOutDistanceMeters:
                              attendance?.checkOutDistanceMeters,
                          branchName: attendance?.branch?.name,
                          branchCode: attendance?.branch?.code,
                          branchLatitude: attendance?.branch?.latitude,
                          branchLongitude: attendance?.branch?.longitude,
                          branchRadiusMeters: attendance?.branch?.radiusMeters,
                          onTap: () => context.pushNamed(
                            AppRoutes.attendanceDetailsName,
                            queryParameters: <String, dynamic>{
                              'checkedIn': state.isCheckedIn.toString(),
                              if (state.checkInTime != null)
                                'checkIn': state
                                    .checkInTime!
                                    .millisecondsSinceEpoch
                                    .toString(),
                              if (state.checkOutTime != null)
                                'checkOut': state
                                    .checkOutTime!
                                    .millisecondsSinceEpoch
                                    .toString(),
                              'duration': state.workingDuration.inSeconds
                                  .toString(),
                            },
                          ),
                        ),
                        SizedBox(height: 16.h),
                        const PrioritiesSection(),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  static String? _checkoutMessage(AttendanceEntity? attendance) {
    return switch (attendance?.checkoutReason) {
      'not_checked_in' => 'home.checkoutReasons.notCheckedIn'.tr(),
      'already_checked_out' => 'home.checkoutReasons.alreadyCheckedOut'.tr(),
      'minimum_work_duration_not_completed' => _minimumDurationMessage(
        remainingSeconds: attendance?.remainingSeconds,
        eligibleAt: attendance?.checkoutEligibleAt,
      ),
      _ => null,
    };
  }

  static String _minimumDurationMessage({
    int? remainingSeconds,
    DateTime? eligibleAt,
  }) {
    final Duration? remaining = remainingSeconds == null
        ? eligibleAt?.difference(DateTime.now())
        : Duration(seconds: remainingSeconds);
    if (remaining == null || remaining.inSeconds <= 0) {
      return 'home.checkoutReasons.minimumDuration'.tr();
    }
    final int remainingMinutes = (remaining.inSeconds + 59) ~/ 60;
    return 'home.checkoutReasons.minimumDurationRemaining'.tr(
      namedArgs: <String, String>{
        'duration': formatAttendanceDuration(
          Duration(minutes: remainingMinutes),
        ),
      },
    );
  }

  static String _failureMessage(Failure failure) {
    if (failure is AttendanceDeviceFailure) {
      return failure.errorMessage.tr();
    }
    if (failure.errorCode == 'MINIMUM_WORK_DURATION_NOT_COMPLETED') {
      final String? eligibleAtValue =
          failure.fieldErrors['checkout_eligible_at']?.first;
      final String? remainingSecondsValue =
          failure.fieldErrors['remaining_seconds']?.first;
      return _minimumDurationMessage(
        remainingSeconds: int.tryParse(remainingSecondsValue ?? ''),
        eligibleAt: eligibleAtValue == null
            ? null
            : DateTime.tryParse(eligibleAtValue)?.toLocal(),
      );
    }
    return failure.errorMessage;
  }

  static Future<void> _handleAttendancePressed(
    BuildContext context, {
    required bool isCheckedIn,
    required bool canCheckOut,
    required String? checkoutMessage,
  }) async {
    final CheckInCubit cubit = context.read<CheckInCubit>();
    if (!isCheckedIn) {
      cubit.checkIn();
      return;
    }

    if (!canCheckOut) {
      _showMessage(
        context,
        checkoutMessage ?? 'home.checkoutReasons.minimumDuration'.tr(),
      );
      return;
    }

    final bool? shouldCheckOut = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text('home.checkoutStatus'.tr()),
        content: Text('home.checkoutReasons.availableNow'.tr()),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text('cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('home.checkOut'.tr()),
          ),
        ],
      ),
    );
    if (shouldCheckOut == true && context.mounted) cubit.checkOut();
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
