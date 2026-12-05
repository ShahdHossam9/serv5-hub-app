import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:serv5_hub/core/navigation/app_routes.dart';
import 'package:serv5_hub/core/theming/app_colors_extension.dart';
import 'package:serv5_hub/core/theming/font_styles.dart';
import 'package:serv5_hub/core/widgets/feedback/custom_snack_bar.dart';

import '../manager/auth_cubit.dart';
import '../manager/auth_state.dart';
import 'widgets/auth_back_bar.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_form_field.dart';
import 'widgets/auth_notice.dart';
import 'widgets/reset_steps.dart';

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key});

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmationController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String password = _passwordController.text;
    if (password.length < 8) {
      CustomSnackBar.show(
        context: context,
        message: 'login.passwordTooShort'.tr(),
        isError: true,
      );
      return;
    }
    if (password != _confirmationController.text) {
      CustomSnackBar.show(
        context: context,
        message: 'login.passwordMismatch'.tr(),
        isError: true,
      );
      return;
    }
    final bool reset = await context.read<AuthCubit>().resetPassword(
      password: password,
      confirmation: _confirmationController.text,
    );
    if (!mounted || !reset) return;
    context.go(
      AppRoutes.login,
      extra: const <String, bool>{'resetSuccess': true},
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isSubmitting = context.select(
      (AuthCubit cubit) => cubit.state is AuthSubmitting,
    );
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(25.w, 16.h, 25.w, 30.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AuthBackBar(
                title: 'login.back'.tr(),
                action: 'login.passwordRecovery'.tr(),
              ),
              SizedBox(height: 51.h),
              const ResetSteps(),
              SizedBox(height: 32.h),
              Text(
                'login.createPasswordTitle'.tr(),
                style: FontStyles.sansBold(
                  context,
                  fontSize: 26.sp,
                  color: context.colors.onBackground,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'login.createPasswordDescription'.tr(),
                style: FontStyles.sansRegular(
                  context,
                  fontSize: 13.sp,
                  color: context.colors.textSecondary,
                ),
              ),
              SizedBox(height: 27.h),
              AuthLabel(label: 'login.newPasswordLabel'.tr()),
              SizedBox(height: 6.h),
              AuthTextField(
                controller: _passwordController,
                hint: 'login.newPasswordHint'.tr(),
                obscureText: _obscurePassword,
                onToggleVisibility: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
              SizedBox(height: 14.h),
              AuthLabel(label: 'login.confirmPasswordLabel'.tr()),
              SizedBox(height: 6.h),
              AuthTextField(
                controller: _confirmationController,
                hint: 'login.confirmPasswordHint'.tr(),
                obscureText: _obscureConfirmation,
                onToggleVisibility: () => setState(
                  () => _obscureConfirmation = !_obscureConfirmation,
                ),
              ),
              SizedBox(height: 14.h),
              AuthNotice(text: 'login.passwordNotice'.tr()),
              SizedBox(height: 28.h),
              AuthButton(
                label: 'login.resetPassword'.tr(),
                isLoading: isSubmitting,
                onPressed: _submit,
              ),
              SizedBox(height: 48.h),
              Text(
                'login.passwordRequirementsNotice'.tr(),
                textAlign: TextAlign.center,
                style: FontStyles.sansRegular(
                  context,
                  fontSize: 11.sp,
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
