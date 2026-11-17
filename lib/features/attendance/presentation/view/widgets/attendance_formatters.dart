import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

String formatAttendanceTime(DateTime dateTime) {
  final int hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
  final String minute = dateTime.minute.toString().padLeft(2, '0');
  final String period =
      (dateTime.hour >= 12 ? 'attendance.pm' : 'attendance.am').tr();
  return '$hour:$minute $period';
}

String formatAttendanceTimeOfDay(TimeOfDay time) {
  final int hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final String minute = time.minute.toString().padLeft(2, '0');
  final String period =
      (time.period == DayPeriod.pm ? 'attendance.pm' : 'attendance.am').tr();
  return '$hour:$minute $period';
}

String formatAttendanceDuration(Duration duration) => 'attendance.duration'.tr(
  namedArgs: <String, String>{
    'hours': duration.inHours.toString(),
    'minutes': duration.inMinutes.remainder(60).toString().padLeft(2, '0'),
  },
);

String localizedAttendanceValue(
  BuildContext context,
  String? value,
  String? arabic,
  String? english,
  String fallback,
) {
  final String languageCode = context.locale.languageCode;
  if (languageCode == 'ar' && arabic != null && arabic.isNotEmpty) {
    return arabic;
  }
  if (languageCode == 'en' && english != null && english.isNotEmpty) {
    return english;
  }
  if (value != null && value.isNotEmpty) return value;
  return fallback;
}
