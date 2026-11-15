# Discover Islam (islamicapp) — Project Rules

<!--
Golden Test:
"Would removing this rule cause the agent to make mistakes?"
If not, cut it.
Only encode project-specific decisions and rules that override defaults.
-->

---

## Project Overview

This is the **Discover Islam** Flutter app (`islamicapp`).

---

## Workflows Protocol (SOPs)
Before writing or modifying any code, the agent MUST inspect the relevant workflow in `.agents/workflows/` and adhere strictly to its execution order:
- Creating a new feature → Read & follow `.agents/rules/create-feature.md` (also available as `/create-feature`)
- Connecting mock to real API → Read & follow `.agents/workflows/connect-api.md`
- Modifying existing screen/logic → Read & follow `.agents/workflows/modify-feature.md`
- Fixing bugs or unexpected behavior → Read & follow `.agents/workflows/debug-issue.md`
- Ingesting an API collection → Read & follow `.agents/workflows/api-collection.md`

The corresponding on-demand Agent Skills are available as `/create-feature`,
`/connect-api`, `/modify-feature`, `/debug-issue`, and `/api-collection`.

Any response violating these workflows will be rejected.

# Section A — General Engineering Rules

## 1) Architecture

* Follow **Clean Architecture** with feature-based organization:
  `presentation → domain → data`.
* Never bypass layers or mix responsibilities.
* **Presentation:** UI, user interaction, and state observation only (`presentation/manager/` for Cubits, `presentation/view/` for Views and Widgets) — no business logic.
* **Domain:** business rules, entities, repository contracts, and use cases.
* **Data:** APIs, models, data sources, serialization, repository implementations, and external services.
* Read existing code and follow established project patterns before introducing new abstractions.

## 2) Shared Code

* Check `lib/core/` before creating shared code.
* Only place code in `core/` when it is genuinely reusable across features.
* The core folder structure is:
  - `core/di/`: Service locator setup with `getIt`.
  - `core/failure/`: Project failures (`Failure`, `ServerFailure`).
  - `core/navigation/`: GoRouter setup (`AppRouter`, `AppRoutes`).
  - `core/network/`: API services and endpoints (`ApiService`, `ApisEndpoints`).
  - `core/services/`: App-level external services (e.g. notifications, WhatsApp).
  - `core/theming/`: Design system tokens (`AppColors`, `AppColorsExtension`, `AppTextStyles`, `FontStyles`, `AppTheme`).
  - `core/utils/`: Constants, shared preferences, language cubit, and context extensions.
  - `core/widgets/`: Shared UI components (`AppButton`, `CustomText`, feedback, loading, buttons, animation).

## 3) Error Handling

* Keep error handling within the established architecture.
* Map errors to `Failure` subtypes under `lib/core/failure/` (e.g. `ServerFailure`).
* Never expose raw exceptions to Presentation.
* Handle loading, empty, success, and error states across UI components using project feedback widgets.

## 4) Change Discipline

* Make the smallest change that solves the problem.
* Fix root causes rather than symptoms.
* Preserve existing behavior, APIs, flows, and UX unless explicitly asked to change them.
* Do not refactor unrelated code.
* Avoid unnecessary file or architecture changes.

## 5) Dependencies

* Do not add a package when Flutter/Dart or an existing dependency already solves the problem.
* Add dependencies only when there is a clear project need.
* Prefer stable and well-maintained packages.

## 6) Security

* Never hardcode secrets, credentials, tokens, or API keys.
* Tokens must be managed via `TokenStorageService`.
* Never log sensitive user credentials.
* Validate input before transmission.

## 7) Testing

* Add focused unit tests for Cubit and Repository logic under `test/features/<feature>/`.
* Widget tests should verify view rendering and flow transitions using `DiscoverIslamApp` wrapped with `EasyLocalization`.
* Tests must be deterministic and behavior-focused.

---

# Section B — Flutter & Dart Rules

## 1) State Management

* Use **flutter_bloc (Cubit)** for feature and application state.
* Do not use Riverpod, Provider, GetX, ChangeNotifier, or ValueNotifier.
* Use `setState` only for simple local UI state (e.g. animation toggles, local controller state).
* Cubits depend on **Use Cases**, never directly on Repositories or Data Sources.
* Place Cubits and States inside `lib/features/<feature>/presentation/manager/`.
* Use `BlocBuilder`/`BlocSelector` at the smallest widget scope that needs the state.
* State classes extend `Equatable` or custom state bases to ensure state equality.

## 2) Domain Purity

* Domain must have **zero Flutter imports** (`package:flutter/...`).
* Domain must not depend on APIs, databases, storage, or external-service implementations.

## 3) Dependency Injection

* Use **GetIt** (`getIt`) as the only service locator.
* Register dependencies in `lib/core/di/service_locator.dart`.
* Group feature dependencies in modular helper functions (e.g. `ensure<Feature>Dependencies()`).
* Check registration before registering: `if (!getIt.isRegistered<T>())`.
* Prefer constructor injection.

## 4) Routing

* Use **GoRouter** defined in `lib/core/navigation/app_routing.dart`.
* Route string constants belong in `lib/core/navigation/app_routes.dart` (`AppRoutes`).
* Use `context.pushNamed` or `context.goNamed` from `lib/core/navigation/navigation_context_extension.dart`.

## 5) Design System & UI

* Use centralized theming and widgets from:
  - `lib/core/theming/` (`context.colors`, `AppColors`, `FontStyles`, `AppTextStyles`)
  - `lib/core/widgets/` (`AppButton`, `CustomText`, `BounceWidget`, `CustomShimmer`, `CustomErrorWidget`, `CustomEmptyWidget`)
* Do not hardcode repeated colors, typography, or raw hex values.
* Feature-specific widgets belong in `lib/features/<feature>/presentation/view/widgets/`.

## 6) Widget & Build Discipline

* Prefer `const` constructors wherever possible.
* Never create `TextEditingController`, `AnimationController`, `FocusNode`, or other lifecycle-dependent objects inside `build()`.
* Dispose controllers and focus nodes properly.
* Keep widgets and functions small and focused.
* Prefer composition over large, monolithic widgets.

## 7) Responsiveness & Performance

* Use `flutter_screenutil_plus` extensions strictly: `.w`, `.h`, `.r`, `.sp`.
* For spacing, use `context.gapH(h)`, `context.gapW(w)`, or `SizedBox(height: h.h, width: w.w)`.
* Use builder-based widgets (`ListView.builder`, `GridView.builder`) for large or dynamic collections.
* Minimize rebuilds using `const`, `BlocSelector`, and appropriate widget boundaries.

## 8) Serialization & Models

* Models manually implement `fromJson`, `toJson`, and `toEntity()`.
* Do not introduce `build_runner` or `json_serializable` unless explicitly instructed.

---

# Section C — Data & External Services

## 1) Backend Agnostic

The architecture must not depend on a specific backend or external service.

External-service-specific code belongs in the **Data layer** only.

```text
UI → Cubit → Use Case → Repository Contract → Repository Impl → Data Source → ApiService
```

Never access `ApiService` or external services directly from Views, Widgets, Cubits, or Domain.

## 2) Network Layer

* Use `ApiService` (`lib/core/network/api_service.dart`) for HTTP operations.
* API endpoints are static constants in `ApisEndpoints` (`lib/core/network/api_end_points.dart`).
* During prototype/mock phases, data sources return seed or concept data matching design specifications.

---

# Section D — Project Structure & Conventions

## 1) Folder Structure

```text
lib/
├── core/
│   ├── di/
│   ├── failure/
│   ├── navigation/
│   ├── network/
│   ├── services/
│   ├── theming/
│   ├── utils/
│   └── widgets/
│
├── features/
│   └── <feature_name>/
│       ├── data/
│       │   ├── datasource/
│       │   ├── models/
│       │   └── repo/
│       ├── domain/
│       │   ├── entities/
│       │   ├── repo/
│       │   └── usecases/
│       └── presentation/
│           ├── manager/
│           └── view/
│               └── widgets/
│
├── app.dart
└── main.dart
```

* Follow this structure for new and modified features.
* Screens are named `<feature>_view.dart` and placed under `presentation/view/`.

## 2) Naming

* Files: `snake_case.dart`
* Screens/Views: `PascalCaseView` (e.g. `CaravansListView`)
* Cubits: `PascalCaseCubit`
* States: `PascalCaseState`
* Entities: `PascalCaseEntity`
* Models: `PascalCaseModel`
* Constants: `camelCase`

## 3) Code Quality

* Follow Effective Dart and `flutter_lints`.
* Use `final` for immutable fields.
* Prefer `const` where possible.
* Reuse existing code before creating new utilities.

---

# Section E — Accessibility & Localization

## 1) Accessibility

* Use `Semantics` when necessary, especially for icon-only controls.
* Maintain sufficient color contrast using `context.colors`.
* Support larger text sizes without clipping or overflow.

## 2) Localization

* Never hardcode user-facing strings.
* Use `easy_localization` syntax: `'key'.tr()`.
* Add every new localization key to **all three supported languages**:
  - `assets/translations/ar.json` (Arabic — default)
  - `assets/translations/en.json` (English)
  - `assets/translations/fr.json` (French)
* Support RTL layout dynamically via `Directionality` and `AppTextStyles.isArabic(context)`.

---

# Section F — Final Checklist

Before completing a task, verify:

* Requested functionality works and existing behavior is preserved.
* Clean Architecture boundaries are respected (`domain` has zero Flutter dependencies).
* Cubits reside in `manager/` and Views in `view/`.
* `getIt` registration is updated in `lib/core/di/service_locator.dart` if new dependencies exist.
* Loading, empty, and error states are handled.
* No hardcoded user-facing strings; all keys exist in `ar.json`, `en.json`, and `fr.json`.
* Responsiveness uses `flutter_screenutil_plus` (`.w`, `.h`, `.r`, `.sp`).
* Design system uses `context.colors`, `FontStyles`, and `AppColors`.
* No unnecessary dependencies or unrelated file modifications.
