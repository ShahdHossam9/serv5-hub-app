import 'package:animated_theme_switcher_plus/animated_theme_switcher_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart' as su;
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/core/theming/app_theme.dart';
import 'package:serv5_hub/core/theming/app_theme_mode.dart';
import 'package:serv5_hub/core/theming/circular_theme_clipper.dart';
import 'package:serv5_hub/core/theming/theme_change_coordinator.dart';
import 'package:serv5_hub/core/theming/theme_cubit.dart';
import 'package:serv5_hub/core/theming/theme_reveal_area.dart';
import 'package:serv5_hub/core/theming/theme_service.dart';
import 'package:serv5_hub/core/theming/top_down_theme_clipper.dart';
import 'package:serv5_hub/core/utils/shared_prefrences_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const Key switchKey = ValueKey<String>('switch-theme');

  Widget buildHarness(
    ThemeCubit cubit, {
    ValueNotifier<int>? areaRebuild,
    Offset? Function()? resolveTransitionOffset,
  }) {
    Widget area(Widget? child) => BlocProvider<ThemeCubit>.value(
      value: cubit,
      child: BlocBuilder<ThemeCubit, AppThemeMode>(
        builder: (BuildContext context, AppThemeMode mode) =>
            ThemeChangeCoordinator(
              mode: mode,
              locale: const Locale('en'),
              resolveTransitionOffset: resolveTransitionOffset,
              child: ThemeRevealArea(child: child ?? const SizedBox.shrink()),
            ),
      ),
    );

    return ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (BuildContext context, Widget? child) => su.ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (BuildContext context, Widget? child) => ThemeProvider(
          initTheme: AppTheme.themeFor(
            cubit.state,
            Brightness.light,
            const Locale('en'),
          ),
          duration: const Duration(milliseconds: 500),
          builder: (BuildContext context, ThemeData theme) =>
              ThemeSwitcher.switcher(
                clipper: CircularThemeClipper(curve: Curves.easeInOutCubic),
                builder: (BuildContext context, ThemeSwitcherState switcher) =>
                    MaterialApp(
                      theme: theme,
                      builder: (BuildContext context, Widget? child) =>
                          areaRebuild == null
                          ? area(child)
                          : ValueListenableBuilder<int>(
                              valueListenable: areaRebuild,
                              builder: (
                                BuildContext context,
                                int value,
                                Widget? _,
                              ) => area(child),
                            ),
                      home: Scaffold(
                        body: Center(
                          child: Builder(
                            builder: (BuildContext context) => IconButton(
                              key: switchKey,
                              icon: const Icon(Icons.brightness_6),
                              onPressed: () =>
                                  context.read<ThemeCubit>().cycleMode(),
                            ),
                          ),
                        ),
                      ),
                    ),
              ),
        ),
      ),
    );
  }

  Future<ThemeCubit> createCubit() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    return ThemeCubit(
      ThemeService(SharedPrefsHelper(sharedPreferences: preferences)),
    );
  }

  test('top-down clipper grows from the top edge', () {
    const TopDownThemeClipper clipper = TopDownThemeClipper();
    const Size size = Size(100, 200);

    expect(
      clipper.getClip(size, Offset.zero, 0).getBounds(),
      Rect.fromLTWH(0, 0, 100, 0),
    );
    expect(
      clipper.getClip(size, Offset.zero, 0.5).getBounds(),
      Rect.fromLTWH(0, 0, 100, 100),
    );
    expect(
      clipper.getClip(size, Offset.zero, 1).getBounds(),
      Rect.fromLTWH(0, 0, 100, 200),
    );
  });

  testWidgets('animated theme reaches MaterialApp', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ThemeProvider(
        initTheme: ThemeData(brightness: Brightness.light),
        duration: Duration.zero,
        builder: (BuildContext context, ThemeData theme) =>
            ThemeSwitcher.switcher(
              builder: (BuildContext context, ThemeSwitcherState switcher) =>
                  MaterialApp(
                    theme: theme,
                    home: ThemeSwitchingArea(
                      child: Builder(
                        builder: (BuildContext context) => ElevatedButton(
                          key: switchKey,
                          onPressed: () => ThemeSwitcher.of(context)
                              .changeTheme(
                                theme: ThemeData(brightness: Brightness.dark),
                              ),
                          child: const Text('switch'),
                        ),
                      ),
                    ),
                  ),
            ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byKey(switchKey))).brightness,
      Brightness.light,
    );

    await tester.tap(find.byKey(switchKey));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byKey(switchKey))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('one tap switches light to dark', (WidgetTester tester) async {
    final ThemeCubit cubit = await createCubit();
    addTearDown(cubit.close);
    await tester.pumpWidget(buildHarness(cubit));
    await tester.pumpAndSettle();

    expect(cubit.state, AppThemeMode.light);
    expect(
      Theme.of(tester.element(find.byKey(switchKey))).brightness,
      Brightness.light,
    );

    await tester.tap(find.byKey(switchKey));
    await tester.pumpAndSettle();

    expect(cubit.state, AppThemeMode.dark);
    expect(
      Theme.of(tester.element(find.byKey(switchKey))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('one tap switches dark to light', (WidgetTester tester) async {
    final ThemeCubit cubit = await createCubit();
    addTearDown(cubit.close);
    await cubit.setMode(AppThemeMode.dark);
    await tester.pumpWidget(buildHarness(cubit));
    await tester.pumpAndSettle();

    expect(cubit.state, AppThemeMode.dark);
    expect(
      Theme.of(tester.element(find.byKey(switchKey))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byKey(switchKey));
    await tester.pumpAndSettle();

    expect(cubit.state, AppThemeMode.system);
    expect(
      Theme.of(tester.element(find.byKey(switchKey))).brightness,
      Brightness.light,
    );
  });

  test('circular clipper covers the furthest corner at full progress', () {
    final CircularThemeClipper clipper = CircularThemeClipper();
    const Size size = Size(400, 800);
    const Offset origin = Offset(380, 60);

    final Rect empty = clipper.getClip(size, origin, 0).getBounds();
    expect(empty.width, 0);
    expect(empty.height, 0);

    final Rect full = clipper.getClip(size, origin, 1).getBounds();
    expect(full.contains(const Offset(0, 0)), isTrue);
    expect(full.contains(const Offset(399, 799)), isTrue);
    expect(full.contains(origin), isTrue);
  });

  testWidgets('switching dark to light keeps the screen after rebuild', (
    WidgetTester tester,
  ) async {
    final ValueNotifier<int> areaRebuild = ValueNotifier<int>(0);
    addTearDown(areaRebuild.dispose);
    final ThemeCubit cubit = await createCubit();
    addTearDown(cubit.close);
    await cubit.setMode(AppThemeMode.dark);

    await tester.pumpWidget(
      buildHarness(
        cubit,
        areaRebuild: areaRebuild,
        resolveTransitionOffset: () => const Offset(380, 60),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byKey(switchKey))).brightness,
      Brightness.dark,
    );

    await cubit.setMode(AppThemeMode.light);
    await tester.pump();
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byKey(switchKey))).brightness,
      Brightness.light,
    );

    areaRebuild.value++;
    await tester.pumpAndSettle();

    expect(find.byKey(switchKey), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rapid taps do not overlap or throw', (
    WidgetTester tester,
  ) async {
    final ThemeCubit cubit = await createCubit();
    addTearDown(cubit.close);

    await tester.pumpWidget(
      buildHarness(
        cubit,
        resolveTransitionOffset: () => tester.getCenter(find.byKey(switchKey)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(switchKey));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tap(find.byKey(switchKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tap(find.byKey(switchKey));
    await tester.pumpAndSettle();

    expect(cubit.state, AppThemeMode.light);
    expect(
      Theme.of(tester.element(find.byKey(switchKey))).brightness,
      Brightness.light,
    );
    expect(tester.takeException(), isNull);
  });
}
