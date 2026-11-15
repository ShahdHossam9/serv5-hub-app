import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/theming/app_colors_extension.dart';
import '../../../../core/theming/font_styles.dart';

class HomeScreen extends StatefulWidget {
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isCheckedIn = false;
  DateTime? _checkInTime;
  Timer? _timer;
  Duration _workingDuration = Duration.zero;
  int _selectedNavigationIndex = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleAttendance() {
    if (_isCheckedIn) {
      _timer?.cancel();
      setState(() {
        _isCheckedIn = false;
        _checkInTime = null;
        _workingDuration = Duration.zero;
      });
      return;
    }

    _checkInTime = DateTime.now();
    setState(() {
      _isCheckedIn = true;
      _workingDuration = Duration.zero;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final DateTime? checkInTime = _checkInTime;
      if (checkInTime == null || !mounted) return;
      setState(() {
        _workingDuration = DateTime.now().difference(checkInTime);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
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
              _buildHeader(context),
              SizedBox(height: 28.h),
              _buildProgress(context),
              SizedBox(height: 12.h),
              _buildAttendanceCard(context),
              SizedBox(height: 12.h),
              _buildNextStep(context),
              SizedBox(height: 16.h),
              _buildSectionHeading(
                context,
                title: 'home.attendanceDetails'.tr(),
                trailing: 'home.today'.tr(),
              ),
              SizedBox(height: 8.h),
              _buildAttendanceDetails(context),
              SizedBox(height: 16.h),
              _buildSectionHeading(context, title: 'home.priorities'.tr()),
              SizedBox(height: 8.h),
              _buildPriorities(context),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(context, colors),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'home.date'.tr(),
                style: FontStyles.sansSemiBold(
                  context,
                  fontSize: 12.sp,
                  color: colors.textSecondary,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'home.greeting'.tr(),
                style: FontStyles.sansBold(
                  context,
                  fontSize: 25.sp,
                  color: colors.brandNavy,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 56.r,
          height: 56.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.brandNavy,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Text(
            'OA',
            style: FontStyles.sansBold(
              context,
              fontSize: 17.sp,
              color: colors.surface,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgress(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Row(
      children: <Widget>[
        _ProgressStep(
          number: _isCheckedIn ? '✓' : '1',
          label: 'home.checkIn'.tr(),
          isComplete: _isCheckedIn,
          isCurrent: !_isCheckedIn,
        ),
        _progressDivider(colors),
        _ProgressStep(
          number: '2',
          label: 'home.work'.tr(),
          isComplete: false,
          isCurrent: _isCheckedIn,
        ),
        _progressDivider(colors),
        _ProgressStep(
          number: '3',
          label: 'home.checkOut'.tr(),
          isComplete: false,
          isCurrent: false,
        ),
      ],
    );
  }

  Widget _progressDivider(AppColorsExtension colors) => Expanded(
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: Container(height: 1.5.h, color: colors.border),
    ),
  );

  Widget _buildAttendanceCard(BuildContext context) {
    final AppColorsExtension colors = context.colors;
    final String elapsed = _formatDuration(_workingDuration);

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
                        color: _isCheckedIn ? colors.success : colors.secondary,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      (_isCheckedIn ? 'home.workingNow' : 'home.notCheckedIn')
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
                  (_isCheckedIn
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
                    _isCheckedIn ? elapsed : '09:00',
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
                  (_isCheckedIn
                          ? 'home.liveWorkingHours'
                          : 'home.scheduleStart')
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
                    onPressed: _toggleAttendance,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isCheckedIn
                          ? colors.secondary
                          : colors.primary,
                      foregroundColor: colors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    icon: Icon(
                      _isCheckedIn
                          ? Icons.logout_rounded
                          : Icons.location_on_outlined,
                      size: 18.r,
                    ),
                    label: Text(
                      (_isCheckedIn ? 'home.checkOut' : 'home.checkIn').tr(),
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

  Widget _buildNextStep(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.border, width: 1.2),
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              color: colors.aiTint,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.arrow_forward_rounded,
              color: colors.primary,
              size: 19.r,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'home.nextStep'.tr(),
                  style: FontStyles.sansBold(
                    context,
                    fontSize: 14.sp,
                    color: colors.brandNavy,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  (_isCheckedIn
                          ? 'home.nextStepCheckedIn'
                          : 'home.nextStepNotCheckedIn')
                      .tr(),
                  style: FontStyles.sansRegular(
                    context,
                    fontSize: 12.sp,
                    color: colors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeading(
    BuildContext context, {
    required String title,
    String? trailing,
  }) {
    final AppColorsExtension colors = context.colors;

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: FontStyles.sansBold(
              context,
              fontSize: 18.sp,
              color: colors.brandNavy,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: FontStyles.sansBold(
              context,
              fontSize: 14.sp,
              color: colors.primary,
            ),
          ),
      ],
    );
  }

  Widget _buildAttendanceDetails(BuildContext context) {
    final AppColorsExtension colors = context.colors;
    final List<(String, String)> rows = _isCheckedIn
        ? <(String, String)>[
            ('home.schedule'.tr(), 'home.flexibleHours'.tr()),
            ('home.actualCheckIn'.tr(), '09:07 AM'),
            ('home.actualCheckOut'.tr(), 'home.afterCheckOut'.tr()),
          ]
        : <(String, String)>[
            ('home.schedule'.tr(), 'home.flexibleHours'.tr()),
            ('home.attendanceRecord'.tr(), 'home.notStarted'.tr()),
            ('home.details'.tr(), 'home.availableAfterCheckIn'.tr()),
          ];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.border, width: 1.2),
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Column(
        children: <Widget>[
          for (int index = 0; index < rows.length; index++) ...<Widget>[
            _DetailRow(label: rows[index].$1, value: rows[index].$2),
            if (index < rows.length - 1)
              Divider(height: 1.h, color: colors.border),
          ],
          if (_isCheckedIn) ...<Widget>[
            Divider(height: 1.h, color: colors.border),
            _DetailRow(
              label: 'home.attendanceStatus'.tr(),
              value: 'home.inProgress'.tr(),
              badge: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPriorities(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.border, width: 1.2),
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Column(
        children: <Widget>[
          _PriorityRow(
            title: 'home.tasks'.tr(),
            summary: 'home.tasksDueToday'.tr(),
            action: 'home.viewTasks'.tr(),
          ),
          Divider(height: 1.h, color: colors.border),
          _PriorityRow(
            title: 'home.requests'.tr(),
            summary: 'home.pendingReview'.tr(),
            action: 'home.review'.tr(),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation(
    BuildContext context,
    AppColorsExtension colors,
  ) {
    final List<(IconData, IconData, String)> items =
        <(IconData, IconData, String)>[
          (Icons.home_outlined, Icons.home_rounded, 'home.navHome'.tr()),
          (
            Icons.checklist_outlined,
            Icons.task_alt_rounded,
            'home.navTasks'.tr(),
          ),
          (Icons.inbox_outlined, Icons.inbox_rounded, 'home.navRequests'.tr()),
          (
            Icons.person_outline_rounded,
            Icons.person_rounded,
            'home.navProfile'.tr(),
          ),
        ];

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        border: Border(top: BorderSide(color: colors.border)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.brandNavy.withValues(alpha: 0.06),
            blurRadius: 16.r,
            offset: Offset(0, -4.h),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 70.h,
          child: Row(
            children: <Widget>[
              for (int index = 0; index < items.length; index++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: _selectedNavigationIndex == index,
                    label: items[index].$3,
                    child: Tooltip(
                      message: items[index].$3,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16.r),
                        onTap: () => setState(() {
                          _selectedNavigationIndex = index;
                        }),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              curve: Curves.easeOutCubic,
                              width: 42.r,
                              height: 34.r,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _selectedNavigationIndex == index
                                    ? colors.aiTint
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(13.r),
                              ),
                              child: Icon(
                                _selectedNavigationIndex == index
                                    ? items[index].$2
                                    : items[index].$1,
                                size: 21.r,
                                color: _selectedNavigationIndex == index
                                    ? colors.primary
                                    : colors.textSecondary,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              items[index].$3,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FontStyles.sansSemiBold(
                                context,
                                fontSize: 10.sp,
                                color: _selectedNavigationIndex == index
                                    ? colors.primary
                                    : colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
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

class _ProgressStep extends StatelessWidget {
  const _ProgressStep({
    required this.number,
    required this.label,
    required this.isComplete,
    required this.isCurrent,
  });

  final String number;
  final String label;
  final bool isComplete;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;
    final Color foreground = isCurrent
        ? colors.primary
        : isComplete
        ? colors.success
        : colors.textSecondary;
    final Color background = isCurrent
        ? colors.primary
        : isComplete
        ? colors.successTint
        : colors.border;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 30.r,
          height: 30.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Text(
            number,
            style: FontStyles.sansBold(
              context,
              fontSize: 12.sp,
              color: isCurrent ? colors.surface : foreground,
            ),
          ),
        ),
        SizedBox(width: 6.w),
        Text(
          label,
          style: FontStyles.sansSemiBold(
            context,
            fontSize: 11.sp,
            color: foreground,
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.badge = false,
  });

  final String label;
  final String value;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: FontStyles.sansRegular(
                context,
                fontSize: 12.sp,
                color: colors.textSecondary,
              ),
            ),
          ),
          if (badge)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: colors.aiTint,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                value,
                style: FontStyles.sansSemiBold(
                  context,
                  fontSize: 11.sp,
                  color: colors.aiAccent,
                ),
              ),
            )
          else
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: FontStyles.sansBold(
                  context,
                  fontSize: 12.sp,
                  color: value == 'home.notStarted'.tr()
                      ? colors.textSecondary
                      : colors.brandNavy,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PriorityRow extends StatelessWidget {
  const _PriorityRow({
    required this.title,
    required this.summary,
    required this.action,
  });

  final String title;
  final String summary;
  final String action;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: FontStyles.sansRegular(
                    context,
                    fontSize: 12.sp,
                    color: colors.textSecondary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  summary,
                  style: FontStyles.sansBold(
                    context,
                    fontSize: 13.sp,
                    color: colors.brandNavy,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              action,
              textAlign: TextAlign.end,
              style: FontStyles.sansBold(
                context,
                fontSize: 12.sp,
                color: colors.primary,
              ),
            ),
          ),
        ],
      ),
    );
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
    final AppColorsExtension colors = context.colors;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: FontStyles.sansRegular(
                    context,
                    fontSize: 12.sp,
                    color: colors.textSecondary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  summary,
                  style: FontStyles.sansBold(
                    context,
                    fontSize: 13.sp,
                    color: colors.brandNavy,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              action,
              textAlign: TextAlign.end,
              style: FontStyles.sansBold(
                context,
                fontSize: 12.sp,
                color: colors.primary,
              ),
            ),
          ),
        ],
      ),
    );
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
