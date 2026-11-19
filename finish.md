# Serv5 Hub API Integration - Implementation Report

Date: 2026-11-18  
Scope: Tasks, Attendance Today / Check-in / Check-out, Attendance History.  
Authoritative API reference: `docs/new_api.md`.

## 1. Implementation Summary

### Stage 1 - Tasks

Completed.

- Replaced the local in-memory Tasks data source with a remote API-backed data source.
- Integrated:
  - `GET /api/v1/tasks` with `status`, `priority`, `search`, `page`, and `per_page`.
  - `GET /api/v1/tasks/{task_id}` for task details.
  - `POST /api/v1/tasks` with `title`, `due_at`, `priority`, and optional non-empty `description` / `team`.
  - `PATCH /api/v1/tasks/{task_id}/status` with `{ "status": ... }`.
- Added pagination via `data[]` and `meta.pagination`.
- Added server-driven status filtering, priority filtering, search, and load-more behavior.
- Added `urgent` task priority support in the domain model, parsing, creation, and badge display. The list priority filter remains `all` / `low` / `medium` / `high`.
- Task details are reloaded through `GET /tasks/{task_id}` after a status update instead of relying only on local optimistic state.
- `POST /tasks` succeeds for `201 Created`, a null body, or a non-map response without inventing a response payload.
- Switched Tasks repository/use cases to `Either<Failure, ...>` and preserved the existing Cubit-based architecture.

### Stage 2 - Attendance Today and Check-in / Check-out

Completed.

- Extended Attendance Today parsing to include:
  - `can_check_out`
  - `checkout_reason`
  - `checkout_eligible_at`
  - `remaining_seconds`
  - `working_card.is_working_now`
  - `working_card.timer_start`
  - `working_card.elapsed_seconds`
  - `working_card.formatted_elapsed`
- Updated `AttendanceEntity.isCheckedIn` to prefer server `is_working_now`, with the previous check-in/check-out time check as fallback.
- Preserved the existing check-in payload.
- Changed check-out to send only the documented fields:
  - `device_id`
  - `latitude`
  - `longitude`
- Updated the home timer to start from the server `elapsed_seconds` baseline instead of deriving everything from check-in time.
- Gated the check-out action on `can_check_out` when checked in.
- Added checkout eligibility messages for:
  - `not_checked_in`
  - `already_checked_out`
  - `minimum_work_duration_not_completed`
- Added handling for `422 MINIMUM_WORK_DURATION_NOT_COMPLETED`, using `details.checkout_eligible_at` to build a localized message with the eligible time.

### Stage 3 - Attendance History

Completed.

- Migrated to the documented `GET /api/v1/attendance/history` response shape:
  - `data.summary`
  - `data.records`
- Removed obsolete response assumptions:
  - `header`
  - `available_months`
  - `previous_days`
  - `statistics`
- Removed undocumented query parameters:
  - `year`
  - `from_date`
  - `to_date`
  - `date`
- Supported query filters are now exactly:
  - `month`
  - `from`
  - `to`
  - `status`
- Supported statuses are now `all`, `present`, `late`, `absent`, `permission`, and `leave`.
- Removed the single-date history filter.
- Kept month and date-range filters. Because the API no longer returns `available_months`, the month selector is populated client-side with the last 12 months plus any currently selected month.
- Updated the history summary card to show only documented summary fields.
- Updated history records to use documented fields and added `late` label handling.
- Updated the history view, Cubit, repository, use case, data source, model, and tests to the new contract.

## 2. Modified Files

### Modified - Application Source

| File | Change |
| --- | --- |
| `assets/translations/ar.json` | Added checkout reason messages, Tasks search/load-more/priority/assignee strings, and Attendance History `late`; removed obsolete history date and minute-stat keys. |
| `assets/translations/en.json` | Same localization changes as the Arabic file. |
| `lib/core/di/service_locator.dart` | Registered `TasksRemoteDataSource`, `GetTaskUseCase`, and updated `TaskDetailsCubit` injection. |
| `lib/core/network/api_end_points.dart` | Added `taskDetails(id)`, changed `taskStatus` to accept a task id, and added the `attendanceAbsences` endpoint constant only. |
| `lib/features/attendance/data/datasource/attendance_history_remote_data_source.dart` | Sends only documented history filters and validates `data.summary` / `data.records` responses. |
| `lib/features/attendance/data/datasource/check_in_remote_data_source.dart` | Uses the documented three-field check-out payload while preserving the existing check-in payload. |
| `lib/features/attendance/data/models/attendance_history_model.dart` | Parses documented `summary` and `records`; removed header/available-months/previous-days parsing. |
| `lib/features/attendance/data/models/attendance_model.dart` | Parses working-card checkout eligibility and timer fields. |
| `lib/features/attendance/data/models/check_in_request_model.dart` | Added `toCheckOutJson()` for `device_id`, `latitude`, and `longitude` only. |
| `lib/features/attendance/data/repo/attendance_history_repository_impl.dart` | Updated repository implementation to the documented filter signature. |
| `lib/features/attendance/domain/entities/attendance_entity.dart` | Added checkout eligibility, working state, and timer fields; updated `isCheckedIn` fallback behavior. |
| `lib/features/attendance/domain/entities/attendance_history_entity.dart` | Replaced header/month/page structures with documented `summary` and `records` entities. |
| `lib/features/attendance/domain/repo/attendance_history_repository.dart` | Updated history repository contract to `month`, `from`, `to`, and `status`. |
| `lib/features/attendance/domain/usecases/get_attendance_history_usecase.dart` | Updated use case signature to documented history filters. |
| `lib/features/attendance/presentation/manager/attendance_details_cubit.dart` | Removed obsolete date and header-driven month logic; loads history with `month`, `from`, `to`, and `status`. |
| `lib/features/attendance/presentation/manager/attendance_details_state.dart` | Removed the obsolete single-date history filter state. |
| `lib/features/attendance/presentation/view/attendance_details_view.dart` | Removed API-driven history header title and single-date callback. |
| `lib/features/attendance/presentation/view/widgets/attendance_card.dart` | Added a checkout eligibility message area. |
| `lib/features/attendance/presentation/view/widgets/attendance_history_content.dart` | Uses `summary` / `records`, updated filter callbacks, and documented empty-state behavior. |
| `lib/features/attendance/presentation/view/widgets/attendance_history_day_card.dart` | Uses documented `day_name` fallback and supports the `late` status. |
| `lib/features/attendance/presentation/view/widgets/attendance_history_filter_bar.dart` | Removed the single-date filter, added `late`, generated month options client-side, and kept documented month/range/status filters. |
| `lib/features/attendance/presentation/view/widgets/attendance_history_statistics_card.dart` | Uses only documented summary values. |
| `lib/features/home/presentation/manager/home_cubit.dart` | Seeds and ticks the working timer from server `elapsed_seconds`. |
| `lib/features/home/presentation/view/home_view.dart` | Gates check-out on `can_check_out`, adds eligibility messages, and maps the minimum-duration 422 failure. |
| `lib/features/tasks/data/models/task_model.dart` | Added API JSON parsing for ids, priorities, statuses, assignees, timestamps, and progress. |
| `lib/features/tasks/data/repo/tasks_repository_impl.dart` | Switched Tasks repository implementation from local data source to remote data source with `Either` results. |
| `lib/features/tasks/domain/entities/task_entity.dart` | Added `assignedTo` and `TaskPriority.urgent`. |
| `lib/features/tasks/domain/repo/tasks_repository.dart` | Replaced local CRUD-heavy contract with paged list, detail, create, and status update operations. |
| `lib/features/tasks/domain/usecases/create_task_usecase.dart` | Updated create inputs to API fields and `Either` result. |
| `lib/features/tasks/domain/usecases/get_tasks_usecase.dart` | Updated list inputs for filters, search, and pagination; returns `TaskPageEntity`. |
| `lib/features/tasks/domain/usecases/update_task_usecase.dart` | Updated to update only task status by id. |
| `lib/features/tasks/presentation/manager/task_details_cubit.dart` | Loads detail via `GetTaskUseCase`; status changes go through the API then refresh details. |
| `lib/features/tasks/presentation/manager/tasks_cubit.dart` | Added server filters/search/pagination/load-more and API-backed create behavior. |
| `lib/features/tasks/presentation/manager/tasks_state.dart` | Added priority/search/pagination state; list filtering is now server-driven. |
| `lib/features/tasks/presentation/view/task_details_view.dart` | Displays assigned-to and API-derived activity timestamps. |
| `lib/features/tasks/presentation/view/tasks_view.dart` | Added search field, priority filters, server error display, load-more, and create success handling. |
| `lib/features/tasks/presentation/view/widgets/task_create_sheet.dart` | Updated create callback to return success/failure and added field length limits. |
| `lib/features/tasks/presentation/view/widgets/task_status_badge.dart` | Added urgent priority badge styling. |

### Modified - Tests

| File | Change |
| --- | --- |
| `test/features/attendance/data/datasource/attendance_history_remote_data_source_test.dart` | Updated fixtures/assertions for `summary` / `records` and documented filters. |
| `test/features/attendance/data/datasource/check_in_remote_data_source_test.dart` | Added check-out payload verification and updated today parsing coverage. |
| `test/features/attendance/data/models/attendance_history_model_test.dart` | Replaced old header/month fixtures with documented summary/records fixtures. |
| `test/features/attendance/data/models/check_in_request_model_test.dart` | Added documented check-out payload serialization coverage. |
| `test/features/attendance/presentation/attendance_details_view_test.dart` | Updated widget fixture to `summary` / `records`. |
| `test/features/attendance/presentation/manager/attendance_details_cubit_test.dart` | Updated history fake/repository expectations for `month`, `from`, `to`, `status`. |
| `test/features/home/presentation/manager/home_cubit_test.dart` | Added server elapsed-time baseline coverage. |
| `test/features/tasks/presentation/manager/tasks_cubit_test.dart` | Updated for paged remote Tasks behavior, filters, search, create, and status updates. |
| `test/features/tasks/presentation/task_views_test.dart` | Updated view tests for remote-backed details and status changes. |

### Created - Application Source

| File | Change |
| --- | --- |
| `lib/features/tasks/data/datasource/tasks_remote_data_source.dart` | New API data source for Tasks list, detail, create, and status update. |
| `lib/features/tasks/data/models/task_create_request_model.dart` | New request model for the documented create payload. |
| `lib/features/tasks/data/models/task_page_model.dart` | New parser for `data[]` plus `meta.pagination`. |
| `lib/features/tasks/domain/entities/task_page_entity.dart` | New paged Tasks domain entity. |
| `lib/features/tasks/domain/usecases/get_task_usecase.dart` | New use case for task details by id. |

### Created - Tests

| File | Change |
| --- | --- |
| `test/features/tasks/data/datasource/tasks_remote_data_source_test.dart` | New remote Tasks datasource coverage. |
| `test/features/tasks/fake_tasks_repository.dart` | New fake repository used by Tasks tests. |

### Created - Report

| File | Change |
| --- | --- |
| `finish.md` | This implementation report. |

### Deleted Files

None.

### Pre-existing / Unrelated Working Tree Changes

These files were already modified in the working tree and were not changed as part of this API integration:

| File | Note |
| --- | --- |
| `docs/new_api.md` | Existing API document modification; used as the authoritative spec but not edited for this report. |
| `lib/features/attendance/presentation/view/widgets/attendance_details_section.dart` | Existing unrelated UI modification; not part of the completed stages above. |

## 3. API Integration Details

### 3.1 Tasks

Completed endpoints:

- `GET /api/v1/tasks`
  - Query: `status`, `priority`, `search`, `page`, `per_page`.
  - Response: `data[]` plus `meta.pagination`.
  - `all` filter values are omitted from the query.
  - Page size in the UI is `15`.
- `GET /api/v1/tasks/{task_id}`
  - Used for the task details screen and after status changes.
  - Parses `id`, `title`, `description`, `team`, `due_at`, `priority`, `status`, `progress`, `assigned_by`, `assigned_to`, timestamps.
- `POST /api/v1/tasks`
  - Sends `title`, `due_at`, `priority`, and optional non-empty `description` / `team`.
  - No response body is assumed.
  - `201 Created`, null body, or non-map success responses are accepted.
- `PATCH /api/v1/tasks/{task_id}/status`
  - Sends only `{ "status": "..." }`.
  - After success, the details screen reloads `GET /tasks/{task_id}`.

Behavior changes:

- Tasks are no longer dependent on `TasksLocalDataSource` in dependency injection.
- Status and priority filters now trigger server requests.
- Search is sent to the server.
- Pagination is server-driven with explicit load-more.
- `urgent` is supported for parsing, creation, and display.

### 3.2 Attendance Today and Check-in / Check-out

Completed today parsing:

- `can_check_out`
- `checkout_reason`
- `checkout_eligible_at`
- `remaining_seconds`
- `working_card.is_working_now`
- `working_card.timer_start`
- `working_card.elapsed_seconds`
- `working_card.formatted_elapsed`

Behavior changes:

- `AttendanceEntity.isCheckedIn` uses `is_working_now` first.
- Home timer starts from server `elapsed_seconds` and ticks locally.
- Check-out button is disabled when checked in and `can_check_out` is false.
- Checkout reason messages are shown on the attendance card.
- `422 MINIMUM_WORK_DURATION_NOT_COMPLETED` is mapped to a localized eligible-time message.

Check-out request:

```json
{
  "device_id": "string",
  "latitude": 0.0,
  "longitude": 0.0
}
```

Check-in request was not changed because `POST /attendance/check-in` is not documented in `docs/new_api.md`.

### 3.3 Attendance History

Completed endpoint:

- `GET /api/v1/attendance/history`

Supported filters:

- `month` in `YYYY-MM` format.
- `from` in `YYYY-MM-DD` format.
- `to` in `YYYY-MM-DD` format.
- `status`: `all`, `present`, `late`, `absent`, `permission`, `leave`.
- `all` status is omitted from the query.

Response contract:

- `data.summary`
  - `total_days`
  - `present_days`
  - `late_days`
  - `absent_days`
  - `permission_days`
  - `leave_days`
  - `weekend_days`
  - `total_work_hours`
- `data.records[]`
  - `date`
  - `day_name`
  - `day_date_label`
  - `time_range`
  - `duration_label`
  - `status`
  - `status_label`
  - `status_color`
  - `status_bg`
  - `is_off`

Behavior changes:

- Removed API-driven header and available-month parsing.
- Removed single-date filtering.
- Month selection is client-generated because the documented response no longer provides `available_months`.
- Summary card now displays only documented summary values.
- No history pagination or additional controls were added.

## 4. Testing and Verification

### Commands and Results

Final static analysis:

```shell
flutter analyze
```

Result:

```text
No issues found! (ran in 4.5s)
```

Targeted Attendance, Home, and Tasks test suite:

```shell
flutter test test/features/attendance test/features/home test/features/tasks
```

Result:

```text
00:04 +60: All tests passed!
```

Stage 3 focused history tests:

```shell
flutter test test/features/attendance/data/models/attendance_history_model_test.dart test/features/attendance/data/datasource/attendance_history_remote_data_source_test.dart test/features/attendance/presentation/manager/attendance_details_cubit_test.dart test/features/attendance/presentation/attendance_details_view_test.dart
```

Result:

```text
00:05 +12: All tests passed!
```

Attendance history view test rerun after localization cleanup:

```shell
flutter test test/features/attendance/presentation/attendance_details_view_test.dart
```

Result:

```text
00:00 +1: All tests passed!
```

Earlier completed-stage checks:

```shell
flutter test test/features/tasks
```

Result: 7 tests passed.

```shell
flutter test test/features/attendance test/features/home
```

Result: passed.

Formatting check on touched files:

```shell
dart format lib/features/attendance/domain/entities/attendance_history_entity.dart lib/features/attendance/data/models/attendance_history_model.dart lib/features/attendance/data/datasource/attendance_history_remote_data_source.dart lib/features/attendance/domain/repo/attendance_history_repository.dart lib/features/attendance/domain/usecases/get_attendance_history_usecase.dart lib/features/attendance/data/repo/attendance_history_repository_impl.dart lib/features/attendance/presentation/manager/attendance_details_cubit.dart lib/features/attendance/presentation/manager/attendance_details_state.dart lib/features/attendance/presentation/view/attendance_details_view.dart lib/features/attendance/presentation/view/widgets/attendance_history_filter_bar.dart lib/features/attendance/presentation/view/widgets/attendance_history_content.dart lib/features/attendance/presentation/view/widgets/attendance_history_statistics_card.dart lib/features/attendance/presentation/view/widgets/attendance_history_day_card.dart test/features/attendance/data/models/attendance_history_model_test.dart test/features/attendance/data/datasource/attendance_history_remote_data_source_test.dart test/features/attendance/presentation/manager/attendance_details_cubit_test.dart test/features/attendance/presentation/attendance_details_view_test.dart
```

Result:

```text
Formatted 17 files (0 changed) in 0.05 seconds.
```

Translation JSON validation:

```shell
python3 -m json.tool assets/translations/en.json >/dev/null && python3 -m json.tool assets/translations/ar.json >/dev/null && echo ok
```

Result:

```text
ok
```

### Failures and Tests Not Executed

- The full project test suite was not executed as a single command.
- `test/widget_test.dart` was executed separately and currently fails:

```shell
flutter test test/widget_test.dart
```

Result:

```text
Bad state: No element
test/widget_test.dart:129
```

The failure occurs at `ensureVisible(find.text('Forgot password?'))` and appears unrelated to this API integration. It was already present in the working tree before the final verification.

- During an intermediate Stage 3 iteration, analysis/tests failed because `AttendanceHistoryDayEntity.statusLabelAr` was still referenced after the old localized history fields were removed. The reference was corrected, and the final analyze and test runs above pass.
- No Stage 4 tests were added or run because Stage 4 was not implemented.

## 5. Pending Work

### Stage 4 - Company Absences

Not implemented.

The API is documented as:

- `GET /api/v1/attendance/absences`
- Restricted to `admin`, `hr`, and `super_admin`.
- `403 Forbidden` for regular employees.
- Optional filters: `from_date`, `to_date`, `employee_id`, `branch_id`, `page`, `per_page`.

Implementation is pending because:

- The documented API has no explicit mobile UI/navigation mapping entry point in the provided screen-mapping guide.
- The feature is role-restricted to Admin/HR/Super Admin, so the required entry point and visibility rules need clarification before adding UI.
- Adding a standalone screen, route, navigation item, role gate, filters, pagination, and translations would exceed the documented scope without an explicit UI requirement.

Current state:

- Only `ApisEndpoints.attendanceAbsences` exists.
- No absences remote data source, model, entity, repository, use case, Cubit, view, route, navigation entry, or tests have been added.

## 6. Known Issues and Notes

- `POST /api/v1/attendance/check-in` is not documented in `docs/new_api.md`. Existing check-in behavior and payload were preserved and were not changed.
- `POST /api/v1/tasks` has no documented response body. The implementation treats a successful `201`, a null body, or a non-map response as success and does not parse an invented response payload.
- The Tasks API path uses `{task_id}`. The implementation treats the task `id` as a string. Whether the backend expects the numeric id or the `uuid` for detail/status paths is not explicitly clarified beyond the `{task_id}` placeholder.
- Attendance History no longer returns `available_months`. The month filter is populated with the last 12 months plus the currently selected month; this is a client-side UI choice, not server-provided data.
- `urgent` priority is supported in Tasks parsing, creation, and display, but the list priority filter remains `all` / `low` / `medium` / `high` per the earlier scope decision.
- `lib/features/tasks/data/datasource/tasks_local_data_source.dart` remains in the repository but is no longer wired through dependency injection.
- Stage 4 absences remain pending and must not be described as implemented.
- `test/widget_test.dart` currently fails before the final checkout flow assertion because it cannot find the `Forgot password?` widget at line 129. This is unrelated to the completed API work but prevents treating the full widget test as green.
- Pre-existing working tree changes in `docs/new_api.md` and `lib/features/attendance/presentation/view/widgets/attendance_details_section.dart` were not modified, reverted, or included as completed implementation work.
