import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../theming/app_colors_extension.dart';

enum AppTextFormFieldVariant { standard, borderless }

class AppTextFormField extends StatelessWidget {
  const AppTextFormField({
    super.key,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.hintStyle,
    this.counterStyle,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.textDirection,
    this.variant = AppTextFormFieldVariant.standard,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.alignLabelWithHint = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.autovalidateMode,
  });
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? initialValue;
  final String? labelText;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final TextStyle? hintStyle;
  final TextStyle? counterStyle;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final TextDirection? textDirection;
  final AppTextFormFieldVariant variant;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool alignLabelWithHint;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final AutovalidateMode? autovalidateMode;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      initialValue: initialValue,
      validator: validator == null
          ? null
          : (String? value) {
              final String? error = validator!(value);
              if (error != null && error.isNotEmpty) {
                HapticFeedback.vibrate();
              }
              return error;
            },
      autovalidateMode: autovalidateMode,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      textDirection: textDirection ?? Directionality.of(context),
      obscureText: obscureText,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      maxLines: obscureText ? 1 : maxLines,
      minLines: minLines,
      maxLength: maxLength,
      cursorColor: context.colors.lapis,
      decoration: _decoration(context),
    );
  }

  InputDecoration _decoration(BuildContext context) {
    if (variant == AppTextFormFieldVariant.borderless) {
      return InputDecoration(
        hintText: hintText,
        hintStyle: hintStyle ?? TextStyle(color: context.colors.inkSoft),
        helperText: helperText,
        errorText: errorText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
      );
    }

    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(13.r),
      borderSide: BorderSide(color: context.colors.parchmentDeep, width: 1.r),
    );
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      hintStyle: hintStyle ?? TextStyle(color: context.colors.inkSoft),
      counterStyle: counterStyle,
      alignLabelWithHint: alignLabelWithHint,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      prefixIconConstraints: prefixIcon == null
          ? null
          : BoxConstraints(minWidth: 44.w, minHeight: 44.h),
      filled: true,
      fillColor: context.colors.parchmentLight,
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: context.colors.gold, width: 1.3.r),
      ),
      errorBorder: border.copyWith(
        borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
      ),
      focusedErrorBorder: border.copyWith(
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.error,
          width: 1.3.r,
        ),
      ),
    );
  }
}
