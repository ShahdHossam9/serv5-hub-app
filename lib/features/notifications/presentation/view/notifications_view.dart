import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/theming/app_colors_extension.dart';
import '../../../../core/theming/font_styles.dart';
import '../../../../core/utils/extensions/context_extension.dart';
import '../manager/notification_store.dart';

enum _NotificationFilter { all, unread }

class _NotificationItem {
  const _NotificationItem({
    required this.category,
    required this.title,
    required this.description,
    required this.time,
    required this.group,
    required this.isRead,
    required this.icon,
  });

  final String category;
  final String title;
  final String description;
  final String time;
  final String group;
  final bool isRead;
  final IconData icon;
}

class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  _NotificationFilter _filter = _NotificationFilter.all;
  late List<bool> _readStates;

  final List<_NotificationItem> _items = const <_NotificationItem>[
    _NotificationItem(
      category: 'attendance',
      title: 'notifications.attendanceTitle',
      description: 'notifications.attendanceDescription',
      time: '09:07 AM',
      group: 'today',
      isRead: false,
      icon: Icons.access_time_rounded,
    ),
    _NotificationItem(
      category: 'tasks',
      title: 'notifications.taskTitle',
      description: 'notifications.taskDescription',
      time: '08:30 AM',
      group: 'today',
      isRead: false,
      icon: Icons.task_alt_rounded,
    ),
    _NotificationItem(
      category: 'requests',
      title: 'notifications.requestTitle',
      description: 'notifications.requestDescription',
      time: 'Yesterday',
      group: 'yesterday',
      isRead: false,
      icon: Icons.inbox_outlined,
    ),
    _NotificationItem(
      category: 'general',
      title: 'notifications.generalTitle',
      description: 'notifications.generalDescription',
      time: '12 May 2024',
      group: 'earlier',
      isRead: true,
      icon: Icons.campaign_outlined,
    ),
    _NotificationItem(
      category: 'attendance',
      title: 'notifications.attendanceReminderTitle',
      description: 'notifications.attendanceReminderDescription',
      time: '10 May 2024',
      group: 'earlier',
      isRead: true,
      icon: Icons.location_on_outlined,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _readStates = <bool>[
      for (int index = 0; index < _items.length; index++)
        NotificationStore.readIndexes.value.contains(index),
    ];
  }

  int get _unreadCount => _readStates.where((bool value) => !value).length;

  void _markRead(int index) {
    if (_readStates[index]) return;
    setState(() => _readStates[index] = true);
    NotificationStore.readIndexes.value = <int>{
      ...NotificationStore.readIndexes.value,
      index,
    };
  }

  void _markAllRead() {
    setState(() {
      for (int i = 0; i < _readStates.length; i++) {
        _readStates[i] = true;
      }
    });
    NotificationStore.readIndexes.value = <int>{
      for (int index = 0; index < _items.length; index++) index,
    };
  }

  @override
  Widget build(BuildContext context) {
    final List<int> visible = <int>[
      for (int i = 0; i < _items.length; i++)
        if (_filter == _NotificationFilter.all || !_readStates[i]) i,
    ];
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        title: Text('notifications.title'.tr()),
        actions: <Widget>[
          TextButton(
            onPressed: _unreadCount == 0 ? null : _markAllRead,
            child: Text('notifications.markAll'.tr()),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'notifications.unreadCount'.tr(
                    args: <String>['$_unreadCount'],
                  ),
                  style: FontStyles.screenSubtitle(context),
                ),
              ),
              SegmentedButton<_NotificationFilter>(
                segments: <ButtonSegment<_NotificationFilter>>[
                  ButtonSegment(
                    value: _NotificationFilter.all,
                    label: Text('notifications.all'.tr()),
                  ),
                  ButtonSegment(
                    value: _NotificationFilter.unread,
                    label: Text('notifications.unread'.tr()),
                  ),
                ],
                selected: <_NotificationFilter>{_filter},
                onSelectionChanged: (Set<_NotificationFilter> value) =>
                    setState(() => _filter = value.first),
              ),
            ],
          ),
          context.gapH(18),
          if (visible.isEmpty)
            _EmptyNotifications(
              isUnreadFilter: _filter == _NotificationFilter.unread,
            )
          else
            for (final String group in <String>[
              'today',
              'yesterday',
              'earlier',
            ])
              if (visible.any(
                (int index) => _items[index].group == group,
              )) ...<Widget>[
                Text(
                  'notifications.$group'.tr(),
                  style: FontStyles.sectionTitle(context),
                ),
                context.gapH(8),
                for (final int index in visible.where(
                  (int i) => _items[i].group == group,
                ))
                  _NotificationTile(
                    item: _items[index],
                    isRead: _readStates[index],
                    onTap: () => _markRead(index),
                  ),
                context.gapH(18),
              ],
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.item,
    required this.isRead,
    required this.onTap,
  });
  final _NotificationItem item;
  final bool isRead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color background = isRead
        ? context.colors.surface
        : context.colors.aiTint;
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: background,
            border: Border.all(
              color: isRead
                  ? context.colors.border
                  : context.colors.primary.withValues(alpha: .25),
            ),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(item.icon, color: context.colors.primary, size: 22.r),
              context.gapW(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(item.title.tr(), style: FontStyles.cardTitle(context)),
                    context.gapH(4),
                    Text(
                      item.description.tr(),
                      style: FontStyles.cardSubtitle(context),
                    ),
                    context.gapH(8),
                    Text(item.time, style: FontStyles.caption(context)),
                  ],
                ),
              ),
              if (!isRead)
                Padding(
                  padding: EdgeInsetsDirectional.only(top: 5.h, start: 8.w),
                  child: Container(
                    width: 8.r,
                    height: 8.r,
                    decoration: BoxDecoration(
                      color: context.colors.primary,
                      shape: BoxShape.circle,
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

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications({required this.isUnreadFilter});
  final bool isUnreadFilter;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(vertical: 54.h, horizontal: 24.w),
    alignment: Alignment.center,
    child: Column(
      children: <Widget>[
        Icon(
          Icons.notifications_none_rounded,
          size: 48.r,
          color: context.colors.textSecondary,
        ),
        context.gapH(14),
        Text(
          (isUnreadFilter ? 'notifications.noUnread' : 'notifications.empty')
              .tr(),
          textAlign: TextAlign.center,
          style: FontStyles.cardTitle(context),
        ),
      ],
    ),
  );
}
