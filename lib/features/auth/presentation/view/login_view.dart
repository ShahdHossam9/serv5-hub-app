import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:serv5_hub/core/navigation/app_routes.dart';
import 'package:serv5_hub/core/theming/font_styles.dart';
import 'package:serv5_hub/core/widgets/feedback/custom_snack_bar.dart';

import '../manager/auth_cubit.dart';
import '../manager/auth_state.dart';
import 'widgets/auth_brand.dart';

class LoginView extends StatefulWidget {
  const LoginView({
    this.showResetSuccess = false,
    this.showSessionExpired = false,
    super.key,
  });

  final bool showResetSuccess;
  final bool showSessionExpired;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.showSessionExpired) {
        CustomSnackBar.show(
          context: context,
          message: 'Your session expired. Please sign in again.',
          isError: true,
        );
      } else if (widget.showResetSuccess) {
        CustomSnackBar.show(
          context: context,
          message: 'Password updated successfully.',
        );
      }
    });
  }

  Future<void> _submit() async {
    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      CustomSnackBar.show(
        context: context,
        message: 'Enter your email or employee ID and password.',
        isError: true,
      );
      return;
    }

    final bool signedIn = await context.read<AuthCubit>().signIn(
      identifier: _emailController.text.trim(),
      password: _passwordController.text,
      rememberMe: _rememberMe,
    );
    if (!mounted) return;
    if (signedIn) {
      context.go(AppRoutes.home);
      return;
    }
    final AuthState state = context.read<AuthCubit>().state;
    CustomSnackBar.show(
      context: context,
      message: state is AuthFailure
          ? state.message
          : 'Your email, employee ID, or password may be incorrect.',
      isError: true,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isSubmitting = context.select(
      (AuthCubit cubit) => cubit.state is AuthSubmitting,
    );
    final TextStyle labelStyle = FontStyles.sansBold(
      context,
      fontSize: 11.sp,
      color: AppColors.textSecondary,
    );
    final OutlineInputBorder inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: const BorderSide(color: AppColors.border),
    );

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(25.w, 24.h, 25.w, 30.h),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight > 54.h
                      ? constraints.maxHeight - 54.h
                      : 0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const AuthBrand(),
                    SizedBox(height: 48.h),
                    Text(
                      'login.welcome'.tr(),
                      style: FontStyles.sansBold(
                        context,
                        fontSize: 26.sp,
                        color: AppColors.brandNavy,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'login.subtitle'.tr(),
                      style: FontStyles.sansRegular(
                        context,
                        fontSize: 13.sp,
                        color: AppColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    SizedBox(height: 27.h),
                    Text('login.emailLabel'.tr(), style: labelStyle),
                    SizedBox(height: 6.h),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: FontStyles.sansRegular(
                        context,
                        fontSize: 13.sp,
                        color: AppColors.textSecondary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'login.emailHint'.tr(),
                        hintStyle: FontStyles.sansRegular(
                          context,
                          fontSize: 13.sp,
                          color: AppColors.textSecondary,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 13.w,
                          vertical: 18.h,
                        ),
                        border: inputBorder,
                        enabledBorder: inputBorder,
                        focusedBorder: inputBorder.copyWith(
                          borderSide: BorderSide(
                            color: AppColors.primary,
                            width: 1.5.r,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Text('login.passwordLabel'.tr(), style: labelStyle),
                    SizedBox(height: 6.h),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: FontStyles.sansRegular(
                        context,
                        fontSize: 13.sp,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'login.passwordHint'.tr(),
                        hintStyle: FontStyles.sansRegular(
                          context,
                          fontSize: 13.sp,
                          color: AppColors.textPrimary,
                        ),
                        suffixIcon: TextButton(
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          child: Text(
                            'login.show'.tr(),
                            style: FontStyles.sansBold(
                              context,
                              fontSize: 12.sp,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 13.w,
                          vertical: 18.h,
                        ),
                        border: inputBorder,
                        enabledBorder: inputBorder,
                        focusedBorder: inputBorder.copyWith(
                          borderSide: BorderSide(
                            color: AppColors.primary,
                            width: 1.5.r,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 18.h),
                    Row(
                      children: <Widget>[
                        SizedBox(
                          width: 18.w,
                          height: 18.w,
                          child: Checkbox(
                            value: _rememberMe,
                            onChanged: (bool? value) =>
                                setState(() => _rememberMe = value ?? false),
                            side: BorderSide(
                              color: const Color(0xFFC9DCF7),
                              width: 1.5.r,
                            ),
                            fillColor: WidgetStateProperty.all(
                              const Color(0xFFEAF2FF),
                            ),
                            checkColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5.r),
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            'login.remember'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: FontStyles.sansRegular(
                              context,
                              fontSize: 11.sp,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go(AppRoutes.forgotPassword),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'login.forgot'.tr(),
                            style: FontStyles.sansBold(
                              context,
                              fontSize: 12.sp,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 30.h),
                    SizedBox(
                      height: 51.h,
                      child: ElevatedButton(
                        onPressed: isSubmitting ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15.r),
                          ),
                        ),
                        child: isSubmitting
                            ? SizedBox(
                                width: 18.w,
                                height: 18.w,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.r,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.surface,
                                  ),
                                ),
                              )
                            : Text(
                                'login.signIn'.tr(),
                                style: FontStyles.sansRegular(
                                  context,
                                  fontSize: 13.sp,
                                  color: AppColors.surface,
                                ),
                              ),
                      ),
                    ),
                    SizedBox(height: 48.h),
                    Text(
                      'login.footer'.tr(),
                      textAlign: TextAlign.center,
                      style: FontStyles.sansRegular(
                        context,
                        fontSize: 11.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
