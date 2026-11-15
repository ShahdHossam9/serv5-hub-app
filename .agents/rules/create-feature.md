---
trigger: model_decision
description: "Inside-out Clean Architecture workflow for creating a new Flutter feature under lib/features/<feature_name>/."
---

# /create-feature Workflow

## Trigger
Use this workflow when creating a new feature under `lib/features/<feature_name>/`.

## Execution Order (Inside-Out)
1. **Domain Layer:**
   - Define `domain/entities/<feature_name>_entity.dart` (extends `Equatable`).
   - Define `domain/repo/<feature_name>_repo.dart` (abstract interface).
   - Implement `domain/usecases/get_<feature_name>_usecase.dart`.
2. **Data Layer:**
   - Define `data/models/<feature_name>_model.dart` (`fromJson`, `toJson`, `toEntity()`).
   - Implement `data/datasource/<feature_name>_remote_data_source.dart` (injects `ApiService` or provides prototype seed data).
   - Implement `data/repo/<feature_name>_repo_impl.dart` (calls DataSource, maps/propagates `Failure`).
3. **Presentation Layer:**
   - Define `presentation/manager/<feature_name>_state.dart` (extends `Equatable` or custom state base; e.g. `Initial`, `Loading`, `Loaded`, `Error`).
   - Implement `presentation/manager/<feature_name>_cubit.dart` (injects UseCase, emits states).
   - Build `presentation/view/<feature_name>_view.dart` and `presentation/view/widgets/`.
4. **Wiring & Registration:**
   - In `lib/core/di/service_locator.dart`: Create helper function `ensure<Feature>Dependencies()` checking `!getIt.isRegistered<T>()`, register singletons/factories, and call inside `setupServiceLocator()`.
   - In `lib/core/navigation/app_routes.dart`: Add route name/path constants.
   - In `lib/core/navigation/app_routing.dart`: Add `GoRoute` to `AppRouter.createRouter()`.
   - In `assets/translations/`: Add translation keys to `ar.json`, `en.json`, and `fr.json`.