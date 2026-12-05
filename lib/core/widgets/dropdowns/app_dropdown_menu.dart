import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../theming/app_colors_extension.dart';

class AppDropdownItem<T> {
  const AppDropdownItem({
    required this.value,
    required this.label,
    this.secondaryLabel,
  });
  final T value;
  final String label;
  final String? secondaryLabel;
}

/// Shared dropdown used by compact filters and regular form fields.
class AppDropdownMenu<T> extends StatelessWidget {
  const AppDropdownMenu({
    super.key,
    required this.items,
    required this.onChanged,
    this.value,
    this.hintLabel,
    this.hintSecondaryLabel,
    this.leading,
    this.width,
    this.height,
    this.compact = false,
    this.active = false,
    this.textDirection,
  });
  final T? value;
  final List<AppDropdownItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? hintLabel;
  final String? hintSecondaryLabel;
  final Widget? leading;
  final double? width;
  final double? height;
  final bool compact;
  final bool active;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    final TextDirection direction = textDirection ?? Directionality.of(context);
    final Color foreground = active
        ? context.colors.parchmentLight
        : context.colors.ink;
    final Color secondaryForeground = active
        ? context.colors.parchmentLight.withValues(alpha: 0.85)
        : context.colors.inkSoft;

    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: active ? context.colors.lapis : context.colors.parchmentLight,
          borderRadius: BorderRadius.circular(compact ? 9.r : 13.r),
          border: Border.all(
            color: active ? context.colors.lapis : context.colors.parchmentDeep,
            width: 1.r,
          ),
        ),
        child: Directionality(
          textDirection: direction,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              isDense: true,
              alignment: AlignmentDirectional.centerStart,
              padding: EdgeInsets.symmetric(horizontal: 7.w),
              // The compact height belongs to the trigger. Flutter
              // requires dropdown menu items to be at least 48 logical
              // pixels high, so keep the menu accessible independently.
              itemHeight: kMinInteractiveDimension,
              menuMaxHeight: 280.h,
              borderRadius: BorderRadius.circular(11.r),
              dropdownColor: context.colors.parchmentLight,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: compact ? 14.r : 20.r,
                color: foreground,
              ),
              hint: _DropdownLabel(
                label: hintLabel ?? '',
                secondaryLabel: hintSecondaryLabel,
                leading: leading,
                textDirection: direction,
                primaryColor: foreground,
                secondaryColor: secondaryForeground,
                compact: compact,
              ),
              selectedItemBuilder: (BuildContext context) {
                return items
                    .map(
                      (AppDropdownItem<T> item) => _DropdownLabel(
                        label: item.label,
                        secondaryLabel: item.secondaryLabel,
                        leading: leading,
                        textDirection: direction,
                        primaryColor: foreground,
                        secondaryColor: secondaryForeground,
                        compact: compact,
                      ),
                    )
                    .toList();
              },
              items: items
                  .map(
                    (AppDropdownItem<T> item) => DropdownMenuItem<T>(
                      value: item.value,
                      child: _DropdownLabel(
                        label: item.label,
                        secondaryLabel: item.secondaryLabel,
                        textDirection: direction,
                        primaryColor: context.colors.ink,
                        secondaryColor: context.colors.inkSoft,
                        compact: compact,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ),
    );
  }
}

class _DropdownLabel extends StatelessWidget {
  const _DropdownLabel({
    required this.label,
    required this.secondaryLabel,
    this.leading,
    required this.textDirection,
    required this.primaryColor,
    required this.secondaryColor,
    required this.compact,
  });
  final String label;
  final String? secondaryLabel;
  final Widget? leading;
  final TextDirection textDirection;
  final Color primaryColor;
  final Color secondaryColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final Widget text = Align(
      alignment: compact ? Alignment.center : AlignmentDirectional.centerStart,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: compact ? TextAlign.center : TextAlign.start,
        textDirection: textDirection,
        style: TextStyle(
          color: primaryColor,
          // Keep compact labels readable. FittedBox used to shrink long
          // options down to an inconsistent, nearly invisible size.
          fontSize: compact ? 12.sp : 13.sp,
          fontWeight: FontWeight.w700,
          height: 1.15,
        ),
      ),
    );

    if (leading == null) return text;

    return Row(
      textDirection: textDirection,
      children: <Widget>[
        leading!,
        Expanded(child: text),
      ],
    );
  }
}
