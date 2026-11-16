import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';

import 'package:serv5_hub/core/navigation/app_routes.dart';
import 'package:serv5_hub/core/theming/app_colors_extension.dart';
import 'package:serv5_hub/core/theming/font_styles.dart';

enum RequestStatus { pending, approved, rejected }

enum RequestFilter { all, pending, approved, rejected }

class RequestItem {
  const RequestItem({
    required this.title,
    required this.date,
    required this.duration,
    required this.submittedDate,
    required this.status,
  });

  final String title;
  final String date;
  final String duration;
  final String submittedDate;
  final RequestStatus status;
}

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({
    this.onAddRequest,
    this.onLeavePressed,
    this.onPermissionPressed,
    this.onNavigationSelected,
    super.key,
  });

  final VoidCallback? onAddRequest;
  final VoidCallback? onLeavePressed;
  final VoidCallback? onPermissionPressed;
  final ValueChanged<int>? onNavigationSelected;

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  RequestFilter _selectedFilter = RequestFilter.all;

  int _selectedNavigationIndex = 2;

  final int _remainingDays = 14;
  final int _usedDays = 6;
  final int _annualAllowance = 20;

  final List<RequestItem> _requests = const <RequestItem>[
    RequestItem(
      title: 'requests.samples.annualLeave.title',
      date: 'requests.samples.annualLeave.date',
      duration: 'requests.samples.annualLeave.duration',
      submittedDate: 'requests.samples.annualLeave.submittedDate',
      status: RequestStatus.pending,
    ),
    RequestItem(
      title: 'requests.samples.permission.title',
      date: 'requests.samples.permission.date',
      duration: 'requests.samples.permission.duration',
      submittedDate: 'requests.samples.permission.submittedDate',
      status: RequestStatus.approved,
    ),
    RequestItem(
      title: 'requests.samples.sickLeave.title',
      date: 'requests.samples.sickLeave.date',
      duration: 'requests.samples.sickLeave.duration',
      submittedDate: 'requests.samples.sickLeave.submittedDate',
      status: RequestStatus.approved,
    ),
  ];

  List<RequestItem> get _filteredRequests {
    if (_selectedFilter == RequestFilter.all) {
      return _requests;
    }

    return _requests.where((RequestItem request) {
      switch (_selectedFilter) {
        case RequestFilter.all:
          return true;
        case RequestFilter.pending:
          return request.status == RequestStatus.pending;
        case RequestFilter.approved:
          return request.status == RequestStatus.approved;
        case RequestFilter.rejected:
          return request.status == RequestStatus.rejected;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsetsDirectional.fromSTEB(20.w, 20.h, 20.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _buildHeader(context),
                    SizedBox(height: 30.h),
                    _buildLeaveBalance(context),
                    SizedBox(height: 18.h),
                    _buildRequestActions(context),
                    SizedBox(height: 22.h),
                    _buildFilters(context),
                    SizedBox(height: 22.h),
                    _buildRequestsHeader(context),
                    SizedBox(height: 14.h),
                    _buildRequestsList(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(context),
    );
  }

  // Header

  Widget _buildHeader(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'requests.selfService'.tr(),
                style: FontStyles.sansSemiBold(
                  context,
                  fontSize: 14.sp,
                  color: colors.textSecondary,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'requests.title'.tr(),
                style: FontStyles.sansBold(
                  context,
                  fontSize: 30.sp,
                  color: colors.brandNavy,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18.r),
          child: InkWell(
            onTap: widget.onAddRequest,
            borderRadius: BorderRadius.circular(18.r),
            child: Container(
              width: 60.w,
              height: 60.h,
              decoration: BoxDecoration(
                border: Border.all(color: colors.border, width: 1),
                borderRadius: BorderRadius.circular(18.r),
              ),
              child: Icon(
                Icons.add_rounded,
                size: 25.r,
                color: colors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Leave Balance

  Widget _buildLeaveBalance(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    final double progress = _annualAllowance > 0
        ? _usedDays / _annualAllowance
        : 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.fromSTEB(18.w, 18.h, 18.w, 19.h),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.border, width: 1),
        borderRadius: BorderRadius.circular(23.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'requests.leaveBalance'.tr(),
                  style: FontStyles.sansBold(
                    context,
                    fontSize: 16.sp,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              Text(
                'requests.annualLeave'.tr(),
                style: FontStyles.sansSemiBold(
                  context,
                  fontSize: 12.sp,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 19.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                '$_remainingDays',
                style: FontStyles.sansBold(
                  context,
                  fontSize: 42.sp,
                  color: colors.brandNavy,
                  height: 1,
                ),
              ),
              SizedBox(width: 9.w),
              Padding(
                padding: EdgeInsets.only(bottom: 5.h),
                child: Text(
                  'requests.daysAvailable'.tr(),
                  style: FontStyles.sansRegular(
                    context,
                    fontSize: 14.sp,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 18.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(20.r),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7.h,
              backgroundColor: colors.border,
              valueColor: AlwaysStoppedAnimation<Color>(colors.brandNavy),
            ),
          ),
          SizedBox(height: 9.h),
          Text(
            'requests.leaveUsage'.tr(
              namedArgs: <String, String>{
                'used': '$_usedDays',
                'total': '$_annualAllowance',
              },
            ),
            style: FontStyles.sansRegular(
              context,
              fontSize: 13.sp,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // Request Actions

  Widget _buildRequestActions(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _RequestActionButton(
            title: 'requests.leave'.tr(),
            icon: Icons.add_rounded,
            isPrimary: true,
            onTap: widget.onLeavePressed,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: _RequestActionButton(
            title: 'requests.permission'.tr(),
            icon: Icons.add_rounded,
            isPrimary: false,
            onTap: widget.onPermissionPressed,
          ),
        ),
      ],
    );
  }

  // Filters

  Widget _buildFilters(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: RequestFilter.values.map((RequestFilter filter) {
          final bool isSelected = _selectedFilter == filter;

          return Padding(
            padding: EdgeInsetsDirectional.only(end: 8.w),
            child: _RequestFilterChip(
              title: _filterTitle(filter),
              isSelected: isSelected,
              onTap: () {
                setState(() {
                  _selectedFilter = filter;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  String _filterTitle(RequestFilter filter) {
    switch (filter) {
      case RequestFilter.all:
        return 'requests.all'.tr();
      case RequestFilter.pending:
        return 'requests.pending'.tr();
      case RequestFilter.approved:
        return 'requests.approved'.tr();
      case RequestFilter.rejected:
        return 'requests.rejected'.tr();
    }
  }

  // Requests Header

  Widget _buildRequestsHeader(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            'requests.myRequests'.tr(),
            style: FontStyles.sansBold(
              context,
              fontSize: 19.sp,
              color: colors.brandNavy,
            ),
          ),
        ),
        InkWell(
          onTap: () {
            // Connect your filter screen or bottom sheet here.
          },
          borderRadius: BorderRadius.circular(8.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 5.h),
            child: Text(
              'requests.filter'.tr(),
              style: FontStyles.sansSemiBold(
                context,
                fontSize: 14.sp,
                color: colors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Requests List

  Widget _buildRequestsList(BuildContext context) {
    final List<RequestItem> requests = _filteredRequests;

    if (requests.isEmpty) {
      return _buildEmptyRequests(context);
    }

    return Column(
      children: requests.map((RequestItem request) {
        return Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: _RequestCard(request: request),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyRequests(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 35.h),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: <Widget>[
          Icon(Icons.inbox_outlined, size: 35.r, color: colors.textSecondary),
          SizedBox(height: 10.h),
          Text(
            'requests.noRequests'.tr(),
            style: FontStyles.sansMedium(
              context,
              fontSize: 14.sp,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // Bottom Navigation

  Widget _buildBottomNavigation(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    final List<_NavigationItem> items = <_NavigationItem>[
      _NavigationItem(title: 'navigation.home'.tr(), icon: Icons.home_outlined),
      _NavigationItem(
        title: 'navigation.tasks'.tr(),
        icon: Icons.check_rounded,
      ),
      _NavigationItem(
        title: 'navigation.requests'.tr(),
        icon: Icons.calendar_month_rounded,
      ),
      _NavigationItem(
        title: 'navigation.profile'.tr(),
        icon: Icons.person_outline_rounded,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68.h,
          child: Row(
            children: List<Widget>.generate(items.length, (int index) {
              final _NavigationItem item = items[index];
              final bool isSelected = _selectedNavigationIndex == index;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    if (index == 0 && widget.onNavigationSelected == null) {
                      // Fix: Pop to the existing Home route to preserve its state.
                      final GoRouter router = GoRouter.of(context);
                      if (router.canPop()) {
                        router.pop();
                      } else {
                        router.goNamed(AppRoutes.homeName);
                      }
                      return;
                    }

                    setState(() {
                      _selectedNavigationIndex = index;
                    });

                    widget.onNavigationSelected?.call(index);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        item.icon,
                        size: 22.r,
                        color: isSelected
                            ? colors.primary
                            : colors.textSecondary,
                      ),
                      SizedBox(height: 5.h),
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FontStyles.sansMedium(
                          context,
                          fontSize: 10.sp,
                          color: isSelected
                              ? colors.primary
                              : colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// Request Action Button

class _RequestActionButton extends StatelessWidget {
  const _RequestActionButton({
    required this.title,
    required this.icon,
    required this.isPrimary,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool isPrimary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Material(
      color: isPrimary ? colors.primary : colors.surface,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          height: 61.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: isPrimary ? colors.primary : colors.border,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 18.r,
                color: isPrimary ? Colors.white : colors.textPrimary,
              ),
              SizedBox(width: 5.w),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FontStyles.sansSemiBold(
                    context,
                    fontSize: 14.sp,
                    color: isPrimary ? Colors.white : colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Request Filter Chip

class _RequestFilterChip extends StatelessWidget {
  const _RequestFilterChip({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Material(
      color: isSelected ? colors.primary : colors.surface,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 17.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isSelected ? colors.primary : colors.border,
              width: 1,
            ),
          ),
          child: Text(
            title,
            style: FontStyles.sansSemiBold(
              context,
              fontSize: 12.sp,
              color: isSelected ? Colors.white : colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

// Request Card

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request});

  final RequestItem request;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    final Color badgeBackground = _statusBackground(colors);
    final Color badgeForeground = _statusForeground(colors);

    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.fromSTEB(15.w, 17.h, 15.w, 17.h),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: colors.border, width: 1),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  request.title.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FontStyles.sansBold(
                    context,
                    fontSize: 15.sp,
                    color: colors.brandNavy,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  '${request.date.tr()} · ${request.duration.tr()} · '
                  '${'requests.submitted'.tr(namedArgs: <String, String>{'date': request.submittedDate.tr()})}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: FontStyles.sansRegular(
                    context,
                    fontSize: 11.sp,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Container(
            constraints: BoxConstraints(minWidth: 78.w),
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 11.h),
            decoration: BoxDecoration(
              color: badgeBackground,
              borderRadius: BorderRadius.circular(13.r),
            ),
            child: Text(
              _statusTitle().tr(),
              textAlign: TextAlign.center,
              maxLines: 1,
              style: FontStyles.sansSemiBold(
                context,
                fontSize: 11.sp,
                color: badgeForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusBackground(AppColorsExtension colors) {
    switch (request.status) {
      case RequestStatus.pending:
        return colors.warningTint;
      case RequestStatus.approved:
        return colors.successTint;
      case RequestStatus.rejected:
        return colors.error.withValues(alpha: 0.10);
    }
  }

  Color _statusForeground(AppColorsExtension colors) {
    switch (request.status) {
      case RequestStatus.pending:
        return colors.warning;
      case RequestStatus.approved:
        return colors.success;
      case RequestStatus.rejected:
        return colors.error;
    }
  }

  String _statusTitle() {
    switch (request.status) {
      case RequestStatus.pending:
        return 'requests.pending';
      case RequestStatus.approved:
        return 'requests.approved';
      case RequestStatus.rejected:
        return 'requests.rejected';
    }
  }
}

class _NavigationItem {
  const _NavigationItem({required this.title, required this.icon});

  final String title;
  final IconData icon;
}
