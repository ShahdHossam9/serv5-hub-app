import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

String formatTaskDueDate(BuildContext context, DateTime dueAt) {
  final DateTime today = DateTime.now();
  final DateTime date = DateTime(dueAt.year, dueAt.month, dueAt.day);
  final DateTime currentDate = DateTime(today.year, today.month, today.day);
  final int dayOffset = date.difference(currentDate).inDays;

  if (dayOffset == 0) return 'tasks.dueToday'.tr();
  if (dayOffset == 1) return 'tasks.dueTomorrow'.tr();
  return 'tasks.dueOn'.tr(
    namedArgs: <String, String>{
      'date': DateFormat('d MMM', context.locale.toString()).format(dueAt),
    },
  );
}

String formatTaskDueDateTime(BuildContext context, DateTime dueAt) {
  final String time = DateFormat(
    'hh:mm a',
    context.locale.toString(),
  ).format(dueAt);
  final DateTime today = DateTime.now();
  if (dueAt.year == today.year &&
      dueAt.month == today.month &&
      dueAt.day == today.day) {
    return 'tasks.todayAt'.tr(namedArgs: <String, String>{'time': time});
  }
  return 'tasks.dateAndTime'.tr(
    namedArgs: <String, String>{
      'date': DateFormat('d MMM', context.locale.toString()).format(dueAt),
      'time': time,
    },
  );
}

String formatTaskActivityDate(BuildContext context, DateTime date) =>
    DateFormat('EEEE, d MMM', context.locale.toString()).format(date);

String formatTaskTime(BuildContext context, DateTime date) =>
    DateFormat('hh:mm a', context.locale.toString()).format(date);
