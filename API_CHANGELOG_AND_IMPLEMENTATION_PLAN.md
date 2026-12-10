# API Changelog and Flutter Implementation Plan

**Comparison date:** 2026-12-06  
**Primary reference:** `docs/Serv5_Hub_Complete_API.postman_collection.json`  
**Scope:** Read-only API and Flutter implementation review. No source code was changed.

## 1. Executive Summary

The primary Postman collection contains **42 unique method/path operations**. Comparing its normalized method/path pairs against the union of `new_api.md`, `MOBILE_API_DOCUMENTATION.md`, `ATTENDANCE_IMPLEMENTATION_REPORT.md`, and `app_collection.json` yields the following operation-level classification:

| Classification | Count | Meaning |
|---|---:|---|
| New | 26 | Method/path pairs absent from all four previous references. |
| Modified | 7 | Existing pairs with material query, request, or contract differences in available references. |
| Removed | 0 confirmed | No old method/path is conclusively absent from the new collection. |
| Unchanged | 9 | Existing operation pairs that remain compatible based on available descriptions. |

These counts normalize sample IDs and query values (for example `/tasks/1` becomes `/tasks/{task_id}`). They classify operations, not backend routes. The old `GET /leaves/balances?year=2026` example is still represented by `GET /leaves/balances`; only its sample query disappeared, so it is not counted as removed.

The clearest contract changes are the login request key (`email` to `identifier` in the newest request example), attendance history query/status shape, the absence filter (`from_date`/`to_date` in `new_api.md` versus `date` in the collection), and task creation (`team_id` added). New modules include user registration, role-scoped leave approvals, company/branch administration, dashboard and reports, teams, and absent-employee task reassignment.

The app already has real Clean Architecture integrations for authentication, attendance, tasks, leave requests/balances, and attendance history. Company/branch management, admin reports, team administration, absence management, task reassignment, notification backend data, and registration have no corresponding feature integration located. Password-reset screens/use cases exist, but currently use a local/mock data source. Primary collection responses are not saved, so most response compatibility cannot be verified.

## 2. Files Analyzed

- `docs/Serv5_Hub_Complete_API.postman_collection.json` — primary latest collection (42 operations).
- `docs/new_api.md` — task, attendance eligibility/history/absence documentation.
- `docs/MOBILE_API_DOCUMENTATION.md` — prior mobile API contract and screen mapping.
- `docs/ATTENDANCE_IMPLEMENTATION_REPORT.md` — implementation evidence and verification limitations.
- `docs/app_collection.json` — previous Postman collection (12 operations).
- `.github/copilot-instructions.md`, applicable `.agents` architecture/network/API-collection rules.
- `lib/core/network/api_end_points.dart`, `api_service.dart`, `auth_session_manager.dart`, DI and relevant feature files under `lib/features/{auth,attendance,tasks,requests,profile,notifications,home}`.

The collection includes request structures, headers/auth metadata, and descriptions, but **no saved example responses**. Response schemas below are only stated where an older file provides one; otherwise they are explicitly unknown.

## 3. Comparison Methodology

1. Extract requests from both Postman collections and explicit endpoint declarations from the API Markdown docs.
2. Use the attendance implementation report as implementation evidence rather than a complete endpoint catalog.
3. Normalize sample IDs and query values when matching; compare HTTP method, path, query keys, body keys/semantics, authentication metadata, and available response examples.
4. Cross-check current Dart endpoint constants, remote data sources, models, repositories, use cases, Cubits, dependency wiring, and UI.
5. Classify “new” relative to the union of all old sources. “Unchanged” means compatible in available descriptions, not live-backend verified.

**Count caveat:** The primary list has 42 unique method/path operations. The classification is 26 new, 7 modified, 9 unchanged, and 0 confirmed removed. Response compatibility cannot be confirmed for most primary operations because no primary response examples are saved.

## 4. Newly Introduced Endpoints

Paths below are relative to `https://hub.serv5group.com/api/v1/`. Unless noted, the collection marks Bearer authentication and `Accept: application/json`; JSON writes include `Content-Type: application/json`. The app's `ApiService` supplies session auth and language headers centrally for normal authenticated calls. Request examples are not confirmed validation rules. The primary collection has no saved response examples.

### Authentication and account operations

| Method and path | Purpose / request | Auth and response evidence | Flutter impact |
|---|---|---|---|
| `POST /auth/register` | Create account. Sample: `name`, `email`, `password`, `password_confirmation`, `company_id`, `branch_id`, `device_id`. | Collection marks unauthenticated; response unknown. | New auth flow: request/response models, remote data source, repository contract/impl, use case, Cubit state, registration view/route. Confirm self-registration policy and activation flow. |
| `POST /auth/forgot-password` | Request password reset. Sample `{email}`. | Unauthenticated; response unknown. | Existing screen/use case is local/mock. Integrate auth remote path; confirm email vs current UI identifier and token/OTP flow. |
| `POST /auth/reset-password` | Reset password. Sample `{token,email,password,password_confirmation}`. | Unauthenticated; response unknown. | Existing screen/use case is local/mock. Integrate and reconcile token acquisition, fields, and success/error semantics. |

### System, attendance, and tasks

| Method and path | Purpose / request | Auth and response evidence | Flutter impact |
|---|---|---|---|
| `GET /` | Health check and route map per request description. | No Bearer metadata; response unknown. | Operational/debug use; no current endpoint constant. A user-facing health screen is not implied. |
| `POST /tasks/reassign-absent/{employee_id}` | Automatically reassign absent employee’s pending tasks. Example path uses `/2`; no body. | Bearer; response unknown. | New manager/HR action. Requires policy/authorization confirmation, result model, use case/Cubit action, and confirmation UI. Depends on absence and task ownership rules. |

### Leave and approval operations

| Method and path | Purpose / request | Auth and response evidence | Flutter impact |
|---|---|---|---|
| `GET /leaves/team-requests` | List team requests; sample `status`, `page`, `per_page`. | Bearer; response unknown; collection labels Manager/HR. | Add approval queue to requests feature: paginated models/data source/repo/use case/Cubit and review screen. |
| `POST /leaves/{request_id}/approve` | Approve/reject request; sample `{action:"approve",notes}`. | Bearer; action values described as approve/reject; response unknown. | Add review action and request detail UI; confirm roles, notes, status transitions. |

`GET /leaves/balances`, `GET /leaves`, and `POST /leaves` are present in older sources and are discussed under modified/unchanged operations.

### Company and branch administration

| Method and path | Purpose / sample request | Auth / response | Flutter impact |
|---|---|---|---|
| `GET /companies` | List companies. | Bearer; response unknown. | New admin company list feature and data layers. |
| `POST /companies` | Create; sample `{name,commercial_number,timezone}`. | Bearer; response unknown. | Company form/create operation; validation unclear. |
| `GET /companies/{company_id}` | Show company. | Bearer; response unknown. | Detail or edit-form load. |
| `PUT /companies/{company_id}` | Update; sample `{name,timezone}`. | Bearer; response unknown. | Update model/action and edit UI; PUT full/partial semantics unclear. |
| `DELETE /companies/{company_id}` | Delete company. | Bearer; response unknown. | Destructive admin action; constraints and dependencies unknown. |
| `GET /branches` | List branches. | Bearer; response unknown. | Branch administration; may supply branch selectors elsewhere. |
| `POST /branches` | Create; sample `{company_id,name,latitude,longitude,geofence_radius,wifi_ssid,wifi_bssid}`. | Bearer; response unknown. | Branch form and geo/Wi-Fi configuration; validation and role rules needed. |
| `GET /branches/{branch_id}` | Show branch. | Bearer; response unknown. | Branch detail/edit load. |
| `PUT /branches/{branch_id}` | Update; sample `{name,geofence_radius}`. | Bearer; response unknown. | Branch edit operation; omitted-field behavior unclear. |
| `DELETE /branches/{branch_id}` | Delete branch. | Bearer; response unknown. | Destructive admin action; dependency/retention constraints unknown. |

### Dashboard, reports, and teams

| Method and path | Purpose / sample query/body | Auth / response | Flutter impact |
|---|---|---|---|
| `GET /dashboard/stats` | Dashboard statistics. | Bearer; response unknown. | New role-aware dashboard data layer/UI. Current Home is attendance-centric; metrics and intended roles unknown. |
| `GET /reports/attendance-timesheet` | Sample query `from`, `to`, `branch_id`. | Bearer; response unknown. | HR report feature with date/branch filters; export and pagination needs unknown. |
| `GET /reports/task-workload` | Sample query `department=operations`. | Bearer; response unknown. | Admin/manager reporting feature; schema and filters unknown. |
| `GET /teams` | List teams according to permissions. | Bearer; response unknown. | New team data layer; could supply assignment selectors. Role visibility needs confirmation. |
| `POST /teams` | Create; sample `{name,description,admin_id,member_ids[]}`. | Bearer; description says Super Admin only. | Team form/action and employee/team selectors. |
| `GET /teams/{team_id}` | Team detail. | Bearer; response unknown. | Team detail and membership UI. |
| `POST /teams/{team_id}/assign-admin` | Assign team admin; sample `{admin_id}`. | Bearer; description says Super Admin only. | Role-gated team admin action. |
| `POST /teams/{team_id}/members` | Add members; sample `{member_ids[]}`. | Bearer; response unknown. | Membership management and employee selection. |

## 5. Modified Endpoints

| Operation | Earlier contract/evidence | Primary collection contract | Flutter status / likely change |
|---|---|---|---|
| `POST /auth/login` | Old Postman sends `{email,password,device_name,device_id}`; mobile doc shows `{email,password}`. Existing `AuthRemoteDataSource` follows older collection style. | `{identifier,password,remember_me,device_id}`. | Potential breaking. Update request only after confirming accepted identifier types, device requirements, remember-me semantics, and response token/employee keys. |
| `POST /auth/refresh` | Old collection has `{refresh_token}` and response fields `access_token`, `refresh_token`, `expires_in`, `token`; app refresh is centralized in `ApiService`. | Body sample remains `{refresh_token}`; no response example. | No confirmed request change. Validate token rotation and expiry fields against app parser before changing session code. |
| `GET /attendance/history` | `new_api.md`: `month=YYYY-MM`, `from`/`to`, status includes permission/leave; response has `summary` and `records`. | Sample `month=11&year=2026&status=all&from=...&to=...&page=1&per_page=15`; status description only all/present/late/absent. No response. | Existing history feature exists. Check numeric month/year serialization, pagination, enum values and parser shape. |
| `GET /attendance/absences` | `new_api.md`: `from_date`, `to_date`, optional `employee_id`, `branch_id`, page/per_page; admin/HR scope. | Sample `date`, optional `branch_id`, page/per_page; admin/HR description. | Constant exists, but no absence feature integration located. Confirm date semantics and supported filters before implementing. |
| `GET /tasks` | `new_api.md`: status, priority, search, page, per_page; older collection shows status/priority/page. | Same keys, explicit `per_page`; status and priority values described. | Existing task feature. Verify remote source sends `per_page`/search and response pagination contract. |
| `POST /tasks` | `new_api.md`: title, description, team, due_at, priority, assigned_to_id; validation mentions urgent. | Same core fields plus `team_id`; sample sends both `team_id` and `team`. | Existing create flow. Resolve canonical team field, add team selector/ID if required, and confirm multi-assignee/urgent/date support. |
| `POST /leaves` | Mobile doc and old collection document leave/permission submissions; prior field descriptions vary. Existing requests feature has leave/permission calls. | Unified sample `{type,start_date,end_date,departure_time,reason,attachment_url}`. | Compare current serializer exactly. Ensure permission vs leave field semantics; attachment upload is not specified. |
| `GET /reports/my-attendance-summary` | Old collection uses `start_date`/`end_date`; implementation report says Home switched to `/attendance/today`, leaving a legacy constant. | Query now `month`/`year`. | Constant appears unused for current Home flow. If a report screen uses it, update after confirming response schema. |

**Query variant:** `GET /leaves/balances` appears in the older collection with `year=2026` and in the primary collection without a query. This is not a confirmed route removal; check whether year is optional and whether the current app sends it.

## 6. Removed Endpoints

**No confirmed removed method/path operations.** The old balance query example is a query variant on a route that remains in the new collection. The counts therefore use zero removed routes.

## 7. Unchanged Endpoints

“Unchanged” means method/path and available contract descriptions remain compatible; it does not mean verified against a live backend.

| Method and path | Existing app evidence |
|---|---|
| `GET /auth/me` | `AuthRemoteDataSource` calls `ApisEndpoints.me`. |
| `POST /auth/logout` | `AuthRemoteDataSource` calls logout; primary marks Bearer auth. |
| `POST /attendance/check-in` | Integrated; primary retains five request fields: device_id, latitude, longitude, wifi_ssid, wifi_bssid. |
| `POST /attendance/check-out` | Integrated with same five fields. Collection/new API descriptions add server eligibility policy; confirm actual response/error behavior. |
| `GET /attendance/today` | Integrated and refreshed after actions per attendance implementation report; primary description includes checkout eligibility. |
| `POST /attendance/bind-device` | Endpoint constant exists; verify whether the app actually invokes it and its lifecycle. |
| `GET /tasks/{task_id}` | Existing task data source and detail screen call this operation. |
| `PATCH /tasks/{task_id}/status` | Existing update use case and UI action call this operation. |
| `GET /leaves/balances` | Existing endpoint constant and requests feature; old/new query sample differs, as noted above. |

## 8. Breaking Changes and Compatibility Risks

### Confirmed by the files

- Login uses different request keys in the newest example (`identifier`, `remember_me`) than prior docs (`email`); `device_name` disappears while `device_id` remains.
- Attendance history filters and status values are not consistent between primary collection and `new_api.md`.
- Absence date filtering differs between primary collection (`date`) and prior narrative (`from_date`/`to_date`).
- Task creation adds `team_id`; the collection sends both `team_id` and `team`, so canonical requirements are unclear.
- Approval/team endpoints have role labels but no complete permission matrix.
- Primary collection has no saved response examples for most operations.

### Potential risks requiring schema/code comparison

- Refresh token response fields may not match current ApiService behavior.
- History model may expect `data.summary`/`data.records`, which the new collection does not verify.
- Leave balance/request/approval fields and envelopes may differ from existing models.
- Company/branch update/delete semantics, pagination defaults, timezones and nullable fields are unspecified.
- Registration may conflict with invitation-only or administrator-provisioned accounts.
- The app has local notification UI and Firebase scaffolding, but the primary collection defines no notification API.

## 9. Flutter Implementation Impact

### Existing networking structure

`ApiService` centralizes Dio, session token attachment, refresh/retry, visitor token, and language headers. Endpoint constants live in `lib/core/network/api_end_points.dart`. Feature data sources, models, repositories, use cases, and Cubits are already used for integrated modules. Future work should preserve `View → Cubit → Use Case → Repository contract → Repository implementation → Data Source`.

### Existing features and evidence

| Module | Current evidence | Assessment |
|---|---|---|
| Auth | Login/me/logout remote data source and session manager; forgot/reset screens/use cases route to local data source. | Update login; integrate reset; registration is new. Refresh is centralized. |
| Attendance | Today, check-in/out, history layers and UI; constants for bind-device and absences. | Employee paths implemented. Validate eligibility/history; verify bind invocation; absence feature is missing. |
| Tasks | List/detail/create/status layers, Cubits and screens. | Base operations exist; verify query/team contract. Reassignment is new. |
| Requests/leaves | Balances/list/create leave/permission layers and screens. | Employee flows exist; reconcile payload; team approvals are new. |
| Profile | UI reads current auth user; no distinct profile edit API in collection. | `/auth/me` may be profile source; no profile mutation endpoint supplied. |
| Notifications | Local `NotificationStore`/view and service scaffolding; no backend API located. | No notification integration can be derived from this collection. |
| Home/dashboard | Home consumes attendance state. | Dashboard stats is new; metrics/target roles unknown. |
| Companies/branches/teams/reports | No corresponding feature integration located. | New admin feature families. |

## 10. Existing Features That Need Updates

1. **Auth login:** request model/serializer and remote data source; confirm identifier and response semantics while retaining centralized refresh/session handling.
2. **Password reset:** replace local/mock path with forgot/reset API calls; confirm how the reset token reaches the user.
3. **Attendance today/check-out:** validate eligibility fields and ensure checkout enablement uses server response rather than a locally duplicated 8-hour rule.
4. **Attendance history:** reconcile month/year, from/to, status set, pagination, and model/parser shape.
5. **Task list/create:** verify `per_page`, filters, `team_id` versus `team`, and supported priority/assignment fields.
6. **Leave submission/balances:** compare current serialized bodies and year query against the primary contract.
7. **Device binding:** verify `bind-device` is invoked and lifecycle matches backend requirements.

## 11. Completely New Features That Need Implementation

- Registration, if product confirms self-registration is allowed.
- Manager/HR team request review and approve/reject flow.
- Admin/HR absence list and filtering.
- Task reassignment for absent employees.
- Company and branch administration (CRUD and geo/Wi-Fi setup).
- Team management (list/detail/create/admin assignment/member management).
- Dashboard statistics and attendance/task workload reports.
- Optional health display only if product requires it; endpoint presence alone does not require a screen.

## 12. Required Models, Repositories, Data Sources, Cubits, and UI Changes

Exact response model fields cannot be specified for endpoints whose responses are missing. Obtain representative JSON first; use hand-written serialization and feature-first Clean Architecture.

| Feature | Likely additions/updates |
|---|---|
| Auth | Update login request model; add registration request/response models and remote call, use case/repo/Cubit/view/route if approved. Route reset calls from local to remote data source. |
| Attendance | Extend today/history models only for confirmed fields. Add absence entity/model, datasource method, repo, use case, Cubit and role-gated view. Verify bind-device call. |
| Tasks | Add/verify `teamId` in create request/entity/UI. Add reassignment result model, remote call, repository method, use case, Cubit action/state and manager confirmation UI. |
| Requests | Align leave serialization. Add team-request page/approval models, datasource/repo/use cases/Cubit state and review views/actions. Adjust balances only if schema differs. |
| Companies/branches | New entities, request/response models, data source, repository contract/implementation, CRUD use cases, Cubit/state, list/detail/form screens, routes and role gating. |
| Teams | Team/member/admin models and entities; list/detail/create/assign/add-member calls and use cases; Cubit and list/detail/member-management screens. Employee selector dependency must be identified. |
| Dashboard/reports | Typed models only after response examples; datasource/repo/use cases/Cubit and role-specific screens with confirmed filters. |
| Notifications | No backend-layer additions can be derived; request a notification contract before implementing inbox API behavior. |

New UI labels require Arabic and English localization. Routes and DI should follow the existing project wiring. No source code was changed in this analysis.

## 13. Dependencies and Implementation Order

1. Obtain response/error JSON, roles/permissions, validation rules, pagination behavior, and date formats; resolve login/history/absence/task/leave discrepancies first.
2. Confirm employee/branch/team selector data and paginated envelopes before designing shared behavior.
3. Align existing employee flows: auth/reset, attendance eligibility/history, task list/create, leave request/balance.
4. Implement absences and team request review; then task reassignment, which depends on absence and task-transfer rules.
5. Implement companies/branches; company data may feed branch creation and selectors.
6. Implement teams; may feed task assignment and approval scope.
7. Implement dashboard/reports after response schemas and role metrics are defined.
8. Implement registration/optional health screen only after product confirms audience and policy.
9. After code approval, add focused contract tests and backend smoke tests.

## 14. Potential Backend Clarifications or Missing Information

- Does login accept `identifier` only or `email` too? Is `device_id` required? What does `remember_me` control? Exact success/error response fields?
- Does refresh return current token-rotation fields and expiry names used by `ApiService`?
- Is registration open, invite-only, or admin-only? Does it return a token? Which company/branch values are allowed?
- What password-reset sequence supplies `token`? Is OTP required despite no OTP endpoint in the new collection?
- What exact fields and nesting does `attendance/today` return for checkout eligibility? Is eligibility server-authoritative? What denial status/body is returned?
- For history, is month numeric or `YYYY-MM`? Are date bounds inclusive? Are permission/leave/weekend statuses valid? What is the response/pagination nesting?
- For absences, is filtering single-date, date-range, or both? Does `employee_id` remain supported? What is the response shape and role matrix?
- Does task create require `team_id`, `team`, or either? Multiple assignees? Are `urgent` and progress supported? What are activity/assignee response fields?
- Are `departure_time` and date range required for permission/leave respectively? How are attachments uploaded? Is balance year optional?
- What actions/statuses apply to approvals, can request owners approve, and are rejection notes required?
- Which roles may access companies, branches, teams, dashboard, reports, and reassign operations? What is the scope (company/branch/team)?
- Are PUT bodies partial or full replacements? What delete constraints/cascades apply?
- What response/error schemas, pagination limits, timezone conventions and nullable fields apply to new modules?
- Is there a notification inbox API? None appears in this collection.

## 15. Final Implementation Checklist

- [ ] Backend confirms discrepancies in Section 14.
- [ ] Add representative success and error examples for every operation to the collection or API spec.
- [ ] Confirm role matrix and audience for admin/HR/Super Admin functions.
- [ ] Reconcile login and password reset before changing current auth behavior.
- [ ] Reconcile attendance eligibility/history/absence fields and filters.
- [ ] Reconcile task team/assignee fields, statuses and pagination.
- [ ] Reconcile leave request, balance and approval semantics.
- [ ] Implement approved APIs through existing ApiService and feature Clean Architecture layers.
- [ ] Add localized UI, DI, routes, and loading/empty/error handling for approved screens.
- [ ] Add focused tests and run analysis/tests after implementation approval.
- [ ] Perform authorized backend smoke testing; mocked tests do not establish server compatibility.

---

**Implementation status:** Analysis only. No Flutter source or previous API documentation files were modified. Actual code changes should wait for approval and resolution of the contract questions above.
