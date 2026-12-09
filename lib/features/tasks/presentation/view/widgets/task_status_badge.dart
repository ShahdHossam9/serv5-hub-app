import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/theming/app_colors_extension.dart';
import '../../../../../core/theming/font_styles.dart';
import '../../../domain/entities/task_entity.dart';

class TaskStatusBadge extends StatelessWidget {
  const TaskStatusBadge({required this.status, this.priority, super.key});

  final TaskStatus? status;
  final TaskPriority? priority;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;
    final String label;
    final Color foreground;
    final Color background;

    if (priority != null) {
      label = 'tasks.priority.${priority!.name}'.tr();
      switch (priority!) {
        case TaskPriority.urgent:
          foreground = colors.error;
          background = colors.warningTint;
        case TaskPriority.high:
          foreground = colors.warning;
          background = colors.warningTint;
        case TaskPriority.medium:
          foreground = colors.aiAccent;
          background = colors.aiTint;
        case TaskPriority.low:
          foreground = colors.successStrong;
          background = colors.successTint;
      }
    } else {
      label = 'tasks.status.${status!.name}'.tr();
      switch (status!) {
        case TaskStatus.pending:
          foreground = colors.textSecondary;
          background = colors.background;
        case TaskStatus.inProgress:
          foreground = colors.aiAccent;
          background = colors.aiTint;
        case TaskStatus.completed:
          foreground = colors.successStrong;
          background = colors.successTint;
        case TaskStatus.cancelled:
          foreground = colors.textSecondary;
          background = colors.background;
      }
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        label,
        style: FontStyles.sansBold(context, fontSize: 11.sp, color: foreground),
      ),
    );
  }
}
