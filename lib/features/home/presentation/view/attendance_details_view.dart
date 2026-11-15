import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../core/navigation/navigation_context_extension.dart';
import '../../../../core/theming/app_colors_extension.dart';
import '../../../../core/theming/font_styles.dart';
import 'widgets/home_bottom_navigation.dart';

class AttendanceDetailsView extends StatefulWidget {
  const AttendanceDetailsView({
    required this.isCheckedIn,
    required this.workingDuration,
    this.checkInTime,
    this.checkOutTime,
    super.key,
  });

  final bool isCheckedIn;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final Duration workingDuration;

  @override
  State<AttendanceDetailsView> createState() => _AttendanceDetailsViewState();
}

class _AttendanceDetailsViewState extends State<AttendanceDetailsView> {
  static const List<_HistoryRecord> _history = <_HistoryRecord>[
    _HistoryRecord(
      dateKey: 'attendance.historyDate1',
      checkIn: TimeOfDay(hour: 8, minute: 54),
      checkOut: TimeOfDay(hour: 17, minute: 2),
      duration: Duration(hours: 8, minutes: 8),
    ),
    _HistoryRecord(
      dateKey: 'attendance.historyDate2',
      checkIn: TimeOfDay(hour: 9, minute: 1),
      checkOut: TimeOfDay(hour: 17, minute: 12),
      duration: Duration(hours: 8, minutes: 11),
    ),
    _HistoryRecord(
      dateKey: 'attendance.historyDate3',
      checkIn: TimeOfDay(hour: 8, minute: 48),
      checkOut: TimeOfDay(hour: 16, minute: 57),
      duration: Duration(hours: 8, minutes: 9),
    ),
  ];

  late Duration _workingDuration = widget.workingDuration;
  Timer? _durationTimer;
  int _selectedNavigationIndex = 0;
  int? _expandedHistoryIndex;
  bool _showHistory = false;

  @override
  void initState() {
    super.initState();
    if (widget.isCheckedIn && widget.checkInTime != null) {
      _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        final Duration elapsed = DateTime.now().difference(widget.checkInTime!);
        if (mounted && elapsed >= Duration.zero) {
          setState(() => _workingDuration = elapsed);
        }
      });
    }
  }

  @override
  void dispose() {
    _durationTimer?.cancel();
    super.dispose();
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
              _DetailsHeader(onBack: () => _goBack(context)),
              SizedBox(height: 30.h),
              _AttendanceTabs(
                showHistory: _showHistory,
                onSelected: (bool showHistory) {
                  setState(() {
                    _showHistory = showHistory;
                    _expandedHistoryIndex = null;
                  });
                },
              ),
              SizedBox(height: 18.h),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _showHistory
                    ? _historyContent(context)
                    : _todayContent(context),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: HomeBottomNavigation(
        selectedIndex: _selectedNavigationIndex,
        colors: colors,
        onSelected: (int index) {
          if (index == 0) {
            _goBack(context);
          } else {
            setState(() => _selectedNavigationIndex = index);
          }
        },
      ),
    );
  }

  Widget _todayContent(BuildContext context) {
    return Column(
      key: const ValueKey<String>('attendance-today'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _TodaySummary(
          checkInTime: widget.checkInTime,
          isCheckedIn: widget.isCheckedIn,
          workingDuration: _workingDuration,
        ),
        SizedBox(height: 16.h),
        _SectionTitle(title: 'attendance.todaysAttendance'.tr()),
        SizedBox(height: 8.h),
        _TodayAttendanceCard(
          checkInTime: widget.checkInTime,
          checkOutTime: widget.checkOutTime,
          isCheckedIn: widget.isCheckedIn,
        ),
        SizedBox(height: 18.h),
        _SectionTitle(title: 'attendance.timeline'.tr()),
        SizedBox(height: 8.h),
        _TimelineCard(
          checkInTime: widget.checkInTime,
          checkOutTime: widget.checkOutTime,
          isCheckedIn: widget.isCheckedIn,
        ),
        SizedBox(height: 14.h),
        _LocationNote(),
      ],
    );
  }

  Widget _historyContent(BuildContext context) {
    return Column(
      key: const ValueKey<String>('attendance-history'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _SectionTitle(title: 'attendance.pastAttendance'.tr()),
        SizedBox(height: 8.h),
        for (int index = 0; index < _history.length; index++) ...<Widget>[
          _HistoryCard(
            record: _history[index],
            expanded: _expandedHistoryIndex == index,
            onTap: () => setState(
              () => _expandedHistoryIndex =
                  _expandedHistoryIndex == index ? null : index,
            ),
          ),
          if (index < _history.length - 1) SizedBox(height: 10.h),
        ],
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

class _DetailsHeader extends StatelessWidget {
  const _DetailsHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'attendance.eyebrow'.tr(),
                style: FontStyles.sansSemiBold(
                  context,
                  fontSize: 13.sp,
                  color: colors.textSecondary,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                'attendance.title'.tr(),
                style: FontStyles.sansBold(
                  context,
                  fontSize: 32.sp,
                  color: colors.brandNavy,
                  height: 1.1,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: 'attendance.back'.tr(),
          child: Material(
            color: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18.r),
              side: BorderSide(color: colors.border, width: 1.2),
            ),
            child: InkWell(
              key: const ValueKey<String>('attendance-back'),
              onTap: onBack,
              borderRadius: BorderRadius.circular(18.r),
              child: SizedBox(
                width: 52.r,
                height: 52.r,
                child: Icon(
                  Icons.chevron_left_rounded,
                  color: colors.brandNavy,
                  size: 25.r,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AttendanceTabs extends StatelessWidget {
  const _AttendanceTabs({
    required this.showHistory,
    required this.onSelected,
  });

  final bool showHistory;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Container(
      height: 42.h,
      padding: EdgeInsets.all(3.r),
      decoration: BoxDecoration(
        color: colors.border.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Row(
        children: <Widget>[
          _AttendanceTab(
            label: 'attendance.today'.tr(),
            selected: !showHistory,
            onTap: () => onSelected(false),
          ),
          _AttendanceTab(
            label: 'attendance.history'.tr(),
            selected: showHistory,
            onTap: () => onSelected(true),
          ),
        ],
      ),
    );
  }
}

class _AttendanceTab extends StatelessWidget {
  const _AttendanceTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: selected ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(19.r),
          child: InkWell(
            key: ValueKey<String>('attendance-tab-$label'),
            borderRadius: BorderRadius.circular(19.r),
            onTap: onTap,
            child: Center(
              child: Text(
                label,
                style: FontStyles.sansBold(
                  context,
                  fontSize: 13.sp,
                  color: selected ? colors.brandNavy : colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({
    required this.checkInTime,
    required this.isCheckedIn,
    required this.workingDuration,
  });

  final DateTime? checkInTime;
  final bool isCheckedIn;
  final Duration workingDuration;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;
    final bool hasAttendance = checkInTime != null;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(17.w, 17.h, 17.w, 18.h),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.border, width: 1.2),
        borderRadius: BorderRadius.circular(22.r),
      ),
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
                  color: hasAttendance ? colors.success : colors.textSecondary,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  hasAttendance
                      ? 'attendance.present'.tr()
                      : 'attendance.notStarted'.tr(),
                  style: FontStyles.sansBold(
                    context,
                    fontSize: 15.sp,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              _StatusBadge(
                label: isCheckedIn
                    ? 'attendance.inProgress'.tr()
                    : hasAttendance
                    ? 'attendance.verified'.tr()
                    : 'attendance.pending'.tr(),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Text(
            'home.date'.tr(),
            style: FontStyles.sansSemiBold(
              context,
              fontSize: 13.sp,
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: 20.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              hasAttendance
                  ? _formatDuration(context, workingDuration)
                  : '--',
              style: FontStyles.sansBold(
                context,
                fontSize: 42.sp,
                color: colors.brandNavy,
                height: 1,
                letterSpacing: -1.5,
              ),
            ),
          ),
          SizedBox(height: 5.h),
          Text(
            'attendance.totalWorkingHours'.tr(),
            style: FontStyles.sansRegular(
              context,
              fontSize: 14.sp,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayAttendanceCard extends StatelessWidget {
  const _TodayAttendanceCard({
    required this.checkInTime,
    required this.checkOutTime,
    required this.isCheckedIn,
  });

  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final bool isCheckedIn;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return _OutlinedCard(
      child: Column(
        children: <Widget>[
          _InfoRow(
            label: 'attendance.schedule'.tr(),
            value: 'attendance.flexibleTarget'.tr(),
          ),
          _rowDivider(colors),
          _InfoRow(
            label: 'attendance.checkIn'.tr(),
            value: checkInTime == null
                ? 'attendance.notRecorded'.tr()
                : _formatTime(context, checkInTime!),
          ),
          _rowDivider(colors),
          _InfoRow(
            label: 'attendance.checkOut'.tr(),
            value: checkOutTime == null
                ? isCheckedIn
                      ? 'attendance.notCheckedOut'.tr()
                      : 'attendance.notRecorded'.tr()
                : _formatTime(context, checkOutTime!),
          ),
          _rowDivider(colors),
          _InfoRow(
            label: 'attendance.status'.tr(),
            value: checkInTime == null
                ? 'attendance.notStarted'.tr()
                : 'attendance.present'.tr(),
            badge: true,
          ),
        ],
      ),
    );
  }

  Widget _rowDivider(AppColorsExtension colors) =>
      Divider(height: 1.h, color: colors.border);
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({
    required this.checkInTime,
    required this.checkOutTime,
    required this.isCheckedIn,
  });

  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final bool isCheckedIn;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;
    final List<Widget> events = <Widget>[];

    if (checkInTime != null) {
      events.add(
        _TimelineEvent(
          title: 'attendance.checkedIn'.tr(),
          subtitle:
              '${_formatTime(context, checkInTime!)} · '
              '${'attendance.locationVerified'.tr()}',
          tag: 'attendance.start'.tr(),
        ),
      );
    }
    if (checkInTime != null && checkOutTime != null) {
      events.add(Divider(height: 1.h, color: colors.border));
    }
    if (checkOutTime != null) {
      events.add(
        _TimelineEvent(
          title: 'attendance.checkedOut'.tr(),
          subtitle:
              '${_formatTime(context, checkOutTime!)} · '
              '${'attendance.locationVerified'.tr()}',
          tag: 'attendance.end'.tr(),
        ),
      );
    }
    if (isCheckedIn && checkOutTime == null) {
      events.add(
        _TimelineEvent(
          title: 'attendance.workInProgress'.tr(),
          subtitle: 'attendance.workInProgressDescription'.tr(),
          tag: 'attendance.active'.tr(),
        ),
      );
    }

    return _OutlinedCard(
      child: events.isEmpty
          ? Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.schedule_rounded,
                    color: colors.textSecondary,
                    size: 20.r,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      'attendance.noActivity'.tr(),
                      style: FontStyles.sansRegular(
                        context,
                        fontSize: 13.sp,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : Column(children: events),
    );
  }
}

class _TimelineEvent extends StatelessWidget {
  const _TimelineEvent({
    required this.title,
    required this.subtitle,
    required this.tag,
  });

  final String title;
  final String subtitle;
  final String tag;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 13.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: FontStyles.sansBold(
                    context,
                    fontSize: 14.sp,
                    color: colors.brandNavy,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  subtitle,
                  style: FontStyles.sansRegular(
                    context,
                    fontSize: 12.sp,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          _StatusBadge(label: tag),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.record,
    required this.expanded,
    required this.onTap,
  });

  final _HistoryRecord record;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        key: ValueKey<String>('history-${record.dateKey}'),
        borderRadius: BorderRadius.circular(18.r),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            border: Border.all(
              color: expanded ? colors.primary : colors.border,
              width: 1.2,
            ),
            borderRadius: BorderRadius.circular(18.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      record.dateKey.tr(),
                      style: FontStyles.sansBold(
                        context,
                        fontSize: 14.sp,
                        color: colors.brandNavy,
                      ),
                    ),
                  ),
                  _StatusBadge(label: _formatDuration(context, record.duration)),
                ],
              ),
              SizedBox(height: 8.h),
              Text(
                '${_formatTimeOfDay(context, record.checkIn)}  ·  '
                '${_formatTimeOfDay(context, record.checkOut)}',
                style: FontStyles.sansRegular(
                  context,
                  fontSize: 12.sp,
                  color: colors.textSecondary,
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeInOut,
                child: expanded
                    ? Padding(
                        padding: EdgeInsets.only(top: 10.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Divider(height: 1.h, color: colors.border),
                            SizedBox(height: 8.h),
                            Text(
                              '${'attendance.checkedIn'.tr()} · '
                              '${_formatTimeOfDay(context, record.checkIn)}',
                              style: FontStyles.sansRegular(
                                context,
                                fontSize: 12.sp,
                                color: colors.textSecondary,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              '${'attendance.checkedOut'.tr()} · '
                              '${_formatTimeOfDay(context, record.checkOut)}',
                              style: FontStyles.sansRegular(
                                context,
                                fontSize: 12.sp,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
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
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: FontStyles.sansRegular(
                context,
                fontSize: 13.sp,
                color: colors.textSecondary,
              ),
            ),
          ),
          if (badge)
            _StatusBadge(label: value)
          else
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: FontStyles.sansBold(
                  context,
                  fontSize: 13.sp,
                  color: colors.brandNavy,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OutlinedCard extends StatelessWidget {
  const _OutlinedCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.border, width: 1.2),
        borderRadius: BorderRadius.circular(19.r),
      ),
      child: child,
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: colors.successTint,
        borderRadius: BorderRadius.circular(11.r),
      ),
      child: Text(
        label,
        style: FontStyles.sansSemiBold(
          context,
          fontSize: 11.sp,
          color: colors.success,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: FontStyles.sansBold(
      context,
      fontSize: 17.sp,
      color: context.colors.brandNavy,
    ),
  );
}

class _LocationNote extends StatelessWidget {
  const _LocationNote();

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: colors.successTint,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.verified_outlined, color: colors.success, size: 20.r),
          SizedBox(width: 9.w),
          Expanded(
            child: Text(
              'attendance.locationNote'.tr(),
              style: FontStyles.sansSemiBold(
                context,
                fontSize: 12.sp,
                color: colors.success,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryRecord {
  const _HistoryRecord({
    required this.dateKey,
    required this.checkIn,
    required this.checkOut,
    required this.duration,
  });

  final String dateKey;
  final TimeOfDay checkIn;
  final TimeOfDay checkOut;
  final Duration duration;
}

String _formatTime(BuildContext context, DateTime dateTime) {
  final int hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
  final String minute = dateTime.minute.toString().padLeft(2, '0');
  final String period = (dateTime.hour >= 12 ? 'attendance.pm' : 'attendance.am')
      .tr();
  return '$hour:$minute $period';
}

String _formatTimeOfDay(BuildContext context, TimeOfDay time) {
  final int hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final String minute = time.minute.toString().padLeft(2, '0');
  final String period = (time.period == DayPeriod.pm
          ? 'attendance.pm'
          : 'attendance.am')
      .tr();
  return '$hour:$minute $period';
}

String _formatDuration(BuildContext context, Duration duration) =>
    'attendance.duration'.tr(
      namedArgs: <String, String>{
        'hours': duration.inHours.toString(),
        'minutes': duration.inMinutes.remainder(60).toString().padLeft(2, '0'),
      },
    );
