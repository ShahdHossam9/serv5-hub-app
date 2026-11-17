import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../core/navigation/navigation_context_extension.dart';
import '../../../../core/theming/app_colors_extension.dart';
import '../manager/attendance_details_cubit.dart';
import '../manager/attendance_details_state.dart';
import 'widgets/attendance_details_components.dart';
import 'widgets/attendance_today_widgets.dart';
import 'widgets/home_bottom_navigation.dart';

class AttendanceDetailsView extends StatelessWidget {
  const AttendanceDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return BlocBuilder<AttendanceDetailsCubit, AttendanceDetailsState>(
      builder: (BuildContext context, AttendanceDetailsState state) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AttendanceDetailsHeader(onBack: () => _goBack(context)),
                  SizedBox(height: 30.h),
                  AttendanceTabs(
                    showHistory: state.showHistory,
                    onSelected: context
                        .read<AttendanceDetailsCubit>()
                        .selectHistory,
                  ),
                  SizedBox(height: 18.h),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: state.showHistory
                        ? _historyContent(context, state)
                        : _todayContent(state),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: HomeBottomNavigation(
            selectedIndex: 0,
            colors: colors,
            onSelected: (int index) {
              const List<String> destinations = <String>[
                AppRoutes.homeName,
                AppRoutes.requestsName,
                AppRoutes.tasksName,
                AppRoutes.profileName,
              ];
              context.goNamed(destinations[index]);
            },
          ),
        );
      },
    );
  }

  Widget _todayContent(AttendanceDetailsState state) {
    return Column(
      key: const ValueKey<String>('attendance-today'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AttendanceTodaySummary(
          checkInTime: state.checkInTime,
          isCheckedIn: state.isCheckedIn,
          workingDuration: state.workingDuration,
        ),
        SizedBox(height: 16.h),
        AttendanceSectionTitle(title: 'attendance.todaysAttendance'.tr()),
        SizedBox(height: 8.h),
        AttendanceTodayCard(
          checkInTime: state.checkInTime,
          checkOutTime: state.checkOutTime,
          isCheckedIn: state.isCheckedIn,
        ),
        SizedBox(height: 18.h),
        AttendanceSectionTitle(title: 'attendance.timeline'.tr()),
        SizedBox(height: 8.h),
        AttendanceTimelineCard(
          checkInTime: state.checkInTime,
          checkOutTime: state.checkOutTime,
          isCheckedIn: state.isCheckedIn,
        ),
        SizedBox(height: 14.h),
        const AttendanceLocationNote(),
      ],
    );
  }

  Widget _historyContent(BuildContext context, AttendanceDetailsState state) {
    return Column(
      key: const ValueKey<String>('attendance-history'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AttendanceSectionTitle(title: 'attendance.pastAttendance'.tr()),
        SizedBox(height: 8.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 28.h),
          decoration: BoxDecoration(
            color: context.colors.surface,
            border: Border.all(color: context.colors.border, width: 1.2),
            borderRadius: BorderRadius.circular(18.r),
          ),
          child: Text(
            'attendance.noHistory'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.textSecondary,
              fontSize: 13.sp,
            ),
          ),
        ),
      ],
    );
  }

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(AppRoutes.homeName);
    }
  }
}
