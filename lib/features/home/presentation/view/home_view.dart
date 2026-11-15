import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/theming/app_colors_extension.dart';
import '../../../../core/navigation/app_routes.dart';
import '../../../../core/navigation/navigation_context_extension.dart';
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
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (BuildContext context, HomeState state) {
        final AppColorsExtension colors = context.colors;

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
                    workingDuration: state.workingDuration,
                    onAttendancePressed: context
                        .read<HomeCubit>()
                        .toggleAttendance,
                  ),
                  SizedBox(height: 12.h),
                  NextStepCard(isCheckedIn: state.isCheckedIn),
                  SizedBox(height: 16.h),
                  AttendanceDetailsSection(
                    isCheckedIn: state.isCheckedIn,
                    checkInTime: state.checkInTime,
                    checkOutTime: state.checkOutTime,
                    onTap: () => context.pushNamed(
                      AppRoutes.attendanceDetailsName,
                      queryParameters: <String, dynamic>{
                        'checkedIn': state.isCheckedIn.toString(),
                        if (state.checkInTime != null)
                          'checkIn': state.checkInTime!
                              .millisecondsSinceEpoch
                              .toString(),
                        if (state.checkOutTime != null)
                          'checkOut': state.checkOutTime!
                              .millisecondsSinceEpoch
                              .toString(),
                        'duration': state.workingDuration.inSeconds.toString(),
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
            onSelected: context.read<HomeCubit>().selectNavigationItem,
            colors: colors,
          ),
        );
      },
    );
  }
}
