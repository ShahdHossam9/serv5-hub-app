import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/features/home/presentation/manager/attendance_details_cubit.dart';
import 'package:serv5_hub/features/home/presentation/manager/attendance_details_state.dart';

void main() {
  group('AttendanceDetailsCubit', () {
    test('switches between today and history tabs', () async {
      final AttendanceDetailsCubit cubit = AttendanceDetailsCubit(
        initialState: const AttendanceDetailsState(showHistory: true),
      );
      addTearDown(cubit.close);

      cubit.selectHistory(false);

      expect(cubit.state.showHistory, isFalse);
    });

    test('updates elapsed duration while checked in', () async {
      final DateTime checkInTime = DateTime(2026, 11, 15, 8);
      DateTime currentTime = checkInTime;
      final AttendanceDetailsCubit cubit = AttendanceDetailsCubit(
        initialState: AttendanceDetailsState(
          isCheckedIn: true,
          checkInTime: checkInTime,
        ),
        now: () => currentTime,
      );
      addTearDown(cubit.close);

      currentTime = checkInTime.add(const Duration(seconds: 5));
      await Future<void>.delayed(const Duration(milliseconds: 1100));

      expect(cubit.state.workingDuration, const Duration(seconds: 5));
    });
  });
}
