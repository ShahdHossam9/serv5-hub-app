import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/failure/failures.dart';
import '../../../../core/navigation/app_routes.dart';
import '../../../../core/navigation/navigation_context_extension.dart';
import '../../../../core/theming/app_colors_extension.dart';
import '../../domain/entities/attendance_device_failure.dart';
import '../manager/check_in_cubit.dart';
import '../manager/check_in_state.dart';
import '../manager/home_cubit.dart';
import '../manager/home_state.dart';
import 'widgets/attendance_card.dart';
import 'widgets/attendance_details_section.dart';
import 'widgets/home_bottom_navigation.dart';
import 'widgets/home_header.dart';
import 'widgets/next_step_card.dart';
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
            final AppColorsExtension colors = context.colors;
            final attendance = state.attendanceRecord;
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
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 20.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const HomeHeader(),
                      SizedBox(height: 12.h),
                      AttendanceCard(
                        isCheckedIn: state.isCheckedIn,
                        isCheckedOut: state.isCheckedOut,
                        isLoading: isLoading,
                        loadingLabelKey: loadingLabelKey,
                        canTakeAction: isReady,
                        workingDuration: state.workingDuration,
                        onAttendancePressed: () {
                          final CheckInCubit cubit = context
                              .read<CheckInCubit>();
                          if (state.isCheckedIn) {
                            cubit.checkOut();
                          } else {
                            cubit.checkIn();
                          }
                        },
                        checkInTime: state.checkInTime,
                        checkOutTime: state.checkOutTime,
                        branchName: attendance?.branch?.name,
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
                      NextStepCard(
                        isCheckedIn: state.isCheckedIn,
                        isCheckedOut: state.isCheckedOut,
                      ),
                      SizedBox(height: 16.h),
                      AttendanceDetailsSection(
                        hasAttendance: state.hasAttendance,
                        isCheckedIn: state.isCheckedIn,
                        checkInTime: state.checkInTime,
                        checkOutTime: state.checkOutTime,
                        attendanceStatusLabel: attendance?.statusLabel,
                        delayMinutes: attendance?.delayMinutes,
                        checkInDistanceMeters:
                            attendance?.checkInDistanceMeters,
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
              bottomNavigationBar: HomeBottomNavigation(
                selectedIndex: state.selectedNavigationIndex,
                onSelected: (int index) async {
                  if (index == 2) {
                    await context.pushNamed(AppRoutes.requestsName);
                    return;
                  }
                  context.read<HomeCubit>().selectNavigationItem(index);
                },
                colors: colors,
              ),
            );
          },
        );
      },
    );
  }

  static String _failureMessage(Failure failure) {
    if (failure is AttendanceDeviceFailure) {
      return failure.errorMessage.tr();
    }
    return failure.errorMessage;
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
