import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:serv5_hub/core/theming/app_colors_extension.dart';

extension ContextExt on BuildContext {
  ThemeData get theme {
    if (!mounted) return ThemeData.light();
    return Theme.of(this);
  }

  TextTheme get textTheme => theme.textTheme;

  T? getThemeExtension<T>() {
    if (!mounted) return null;
    return theme.extension<T>();
  }

  AppColorsExtension get customColors =>
      getThemeExtension<AppColorsExtension>() ?? AppColorsExtension.light;

  double get width {
    if (!mounted) return 375.0;
    return MediaQuery.sizeOf(this).width;
  }

  double get height {
    if (!mounted) return 812.0;
    return MediaQuery.sizeOf(this).height;
  }

  Widget gapH(double h) => SizedBox(height: h.h);
  Widget gapW(double w) => SizedBox(width: w.w);

  bool get isArabic {
    if (!mounted) return true;
    try {
      return Localizations.localeOf(this).languageCode == 'ar';
    } catch (_) {
      return true;
    }
  }
}
