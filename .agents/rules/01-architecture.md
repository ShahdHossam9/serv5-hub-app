# 01 — Architecture & Project Structure

## Rule 1: Project Structure (Mandatory — Never Deviate)

```
lib/
├── core/
│   ├── di/                 → service_locator.dart
│   ├── failure/            → failures.dart
│   ├── navigation/         → app_routes.dart, app_routing.dart, navigation_context_extension.dart
│   ├── network/            → api_end_points.dart, api_service.dart, token_storage_service.dart
│   ├── services/           → shared services (e.g., notification_service.dart)
│   ├── theming/            → app_colors_extension.dart, app_theme.dart, font_styles.dart
│   ├── use_case/           → use_case_with_param.dart, use_case.dart
│   ├── utils/
│   │   ├── change_lang/           → localization_cubit.dart, localization_state.dart
│   │   ├── constants/             → app_constants.dart, assets_paths.dart, storage_keys.dart
│   │   ├── extensions/            → context_extension.dart, string_extensions.dart, null_extensions.dart
│   │   └── local_storage_manager/ → notification_prefs.dart, shared_prefrences_helper.dart
│   └── widgets/             → global reusable widgets (Categorized — See Rule 21)
├── features/
│   └── [feature_name]/
│       ├── data/
│       │   ├── data_sources/      → [feature]_remote_data_source.dart
│       │   ├── models/            → [feature]_model.dart (fromJson, toJson, toEntity)
│       │   └── repos/             → [feature]_repo_impl.dart
│       ├── domain/
│       │   ├── entities/          → [feature]_entity.dart (pure Dart, no dependencies)
│       │   ├── repos/             → [feature]_repo.dart (abstract class)
│       │   └── use_case/          → [feature]_use_case.dart
│       └── presentation/
│           ├── manager/           → [cubit_name]_cubit.dart, [cubit_name]_state.dart (part file)
│           └── view/
│               ├── widgets/       → sub-widgets extracted to StatelessWidget classes
│               └── [screen_name]_view.dart
├── main.dart
└── base_app.dart
```

### Key Rules
- **Feature-First**: Every feature is self-contained in its own folder.
- **Layer Separation**: Data, Domain, and Presentation layers are strictly separated.
- **Domain is Pure Dart**: No Flutter imports in entities or abstract repos.
- **Entities ≠ Models**: Models live in `data/`, entities in `domain/`. Models have `toEntity()`.
- **Responsive Design**: All feature screens and widgets must adapt correctly to different screen sizes and orientations. Use the project's responsive sizing and spacing conventions instead of fixed, unscaled dimensions.

---

## Rule 3: Dependency Injection (Get_It Strategy)

### Setup
- `setupServiceLocator()` must be `async`.
- **Registration Order**:
  1. `RemoteDataSource` → `registerLazySingleton`
  2. `Repository` → `registerLazySingleton`
  3. `UseCase` → `registerLazySingleton`
  4. `Cubit` → `registerFactory` (new instance per screen)
- **Finalization**: Always end with `await getIt.allReady();`.

### Example
```dart
Future<void> setupServiceLocator() async {
  // -- Auth Feature --
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(getIt<ApiService>()),
  );
  getIt.registerLazySingleton<AuthRepo>(
    () => AuthRepoImpl(getIt<AuthRemoteDataSource>()),
  );
  getIt.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(getIt<AuthRepo>()),
  );
  getIt.registerFactory<LoginCubit>(
    () => LoginCubit(getIt<LoginUseCase>()),
  );

  await getIt.allReady();
}
```

---

## Rule 5: Routing & Navigation (Strict Pattern)

- **Location**: All routing files in `core/navigation/`.
- **Router**: Use `onGenerateRoute` with a `switch` on route names. **NO GoRouter.**
- **Injection**: Inject Cubits inside `AppRouter` route cases using `BlocProvider` + `getIt`.
- **Navigation**: Use context extensions only — never `Navigator.of(context).push()` directly.

### Routes Definition
```dart
// app_routes.dart
abstract class AppRoutes {
  static const String loginView = '/loginView';
  static const String homeView = '/homeView';
  static const String productDetails = '/productDetails';
}
```

### Router (onGenerateRoute)
```dart
// app_routing.dart
abstract class AppRouter {
  static Route<dynamic>? onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case AppRoutes.loginView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => getIt<LoginCubit>(),
            child: const LoginView(),
          ),
        );
      case AppRoutes.homeView:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => getIt<BannersCubit>()..getBanners()),
              BlocProvider(create: (_) => getIt<ProductsCubit>()..getProducts()),
            ],
            child: const HomeView(),
          ),
        );
      default:
        return _errorRoute();
    }
  }
}
```

### Navigation Context Extensions
```dart
// navigation_context_extension.dart
extension Navigation on BuildContext {
  Future<dynamic> pushNamed(String routeName, {Object? arguments}) {
    return Navigator.of(this).pushNamed(routeName, arguments: arguments);
  }
  Future<dynamic> pushReplacementNamed(String routeName, {Object? arguments}) {
    return Navigator.of(this).pushReplacementNamed(routeName, arguments: arguments);
  }
  Future<dynamic> pushNamedAndRemoveUntil(String routeName, {required RoutePredicate predicate}) {
    return Navigator.of(this).pushNamedAndRemoveUntil(routeName, predicate);
  }
  void pop() => Navigator.of(this).pop();
  bool canPop() => Navigator.of(this).canPop();
}

// Usage in Views
context.pushNamed(AppRoutes.productDetails, arguments: productId);
context.pop();
```

### BlocProvider Location Rules
- **Global Cubits** (ThemeCubit, LocalizationCubit) → `base_app.dart` with `MultiBlocProvider`.
- **Feature Cubits** → Injected inside `AppRouter` route cases. **NEVER in main.dart.**
