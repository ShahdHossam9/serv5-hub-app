import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/theming/app_colors_extension.dart';
import '../../../../../core/theming/font_styles.dart';

class HomeBottomNavigation extends StatelessWidget {
  const HomeBottomNavigation({
    required this.selectedIndex,
    required this.onSelected,
    required this.colors,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final AppColorsExtension colors;

  @override
  Widget build(BuildContext context) {
    final List<(IconData, IconData, String)> items =
        <(IconData, IconData, String)>[
          (Icons.home_outlined, Icons.home_rounded, 'home.navHome'.tr()),
          (Icons.inbox_outlined, Icons.inbox_rounded, 'home.navRequests'.tr()),
          (
            Icons.checklist_outlined,
            Icons.task_alt_rounded,
            'home.navTasks'.tr(),
          ),
          (
            Icons.person_outline_rounded,
            Icons.person_rounded,
            'home.navProfile'.tr(),
          ),
        ];

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        border: Border(top: BorderSide(color: colors.border)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.brandNavy.withValues(alpha: 0.06),
            blurRadius: 16.r,
            offset: Offset(0, -4.h),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 70.h,
          child: Row(
            children: <Widget>[
              for (int index = 0; index < items.length; index++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: selectedIndex == index,
                    label: items[index].$3,
                    child: Tooltip(
                      message: items[index].$3,
                      child: InkWell(
                        key: ValueKey<String>('bottom-navigation-$index'),
                        borderRadius: BorderRadius.circular(16.r),
                        onTap: () => onSelected(index),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              curve: Curves.easeOutCubic,
                              width: 42.r,
                              height: 34.r,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: selectedIndex == index
                                    ? colors.aiTint
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(13.r),
                              ),
                              child: Icon(
                                selectedIndex == index
                                    ? items[index].$2
                                    : items[index].$1,
                                size: 21.r,
                                color: selectedIndex == index
                                    ? colors.primary
                                    : colors.textSecondary,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              items[index].$3,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FontStyles.sansSemiBold(
                                context,
                                fontSize: 10.sp,
                                color: selectedIndex == index
                                    ? colors.primary
                                    : colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
