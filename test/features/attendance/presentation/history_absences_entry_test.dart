import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/features/attendance/presentation/view/widgets/history_absences_entry.dart';

void main() {
  test('History absences entry is limited to the exact admin role', () {
    expect(HistoryAbsencesEntry.isVisibleForRole('super_admin'), isTrue);
    expect(HistoryAbsencesEntry.isVisibleForRole('admin'), isFalse);
    expect(HistoryAbsencesEntry.isVisibleForRole('employee'), isFalse);
    expect(HistoryAbsencesEntry.isVisibleForRole('hr'), isFalse);
    expect(HistoryAbsencesEntry.isVisibleForRole('Admin'), isFalse);
    expect(HistoryAbsencesEntry.isVisibleForRole(null), isFalse);
  });
}
