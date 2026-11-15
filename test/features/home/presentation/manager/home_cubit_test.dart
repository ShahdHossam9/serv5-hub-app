import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/features/home/presentation/manager/home_cubit.dart';

void main() {
  group('HomeCubit', () {
    test('keeps check-in and duration details after check out', () async {
      DateTime currentTime = DateTime(2026, 11, 15, 9);
      final DateTime checkInTime = currentTime;
      final HomeCubit cubit = HomeCubit(now: () => currentTime);
      addTearDown(cubit.close);

      cubit.toggleAttendance();

      expect(cubit.state.isCheckedIn, isTrue);
      expect(cubit.state.checkInTime, checkInTime);
      expect(cubit.state.workingDuration, Duration.zero);

      cubit.selectNavigationItem(2);
      expect(cubit.state.selectedNavigationIndex, 2);

      currentTime = currentTime.add(const Duration(hours: 7, minutes: 56));
      cubit.toggleAttendance();

      expect(cubit.state.isCheckedIn, isFalse);
      expect(cubit.state.checkInTime, checkInTime);
      expect(cubit.state.checkOutTime, currentTime);
      expect(
        cubit.state.workingDuration,
        const Duration(hours: 7, minutes: 56),
      );

      currentTime = currentTime.add(const Duration(hours: 1));
      cubit.toggleAttendance();
      expect(cubit.state.isCheckedIn, isTrue);
      expect(cubit.state.checkOutTime, isNull);
      expect(cubit.state.checkInTime, currentTime);
      expect(cubit.state.workingDuration, Duration.zero);
    });
  });
}
