import 'package:easy_localization/easy_localization.dart';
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
import 'widgets/auth_brand.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_form_field.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String identifier = _emailController.text.trim();
    if (identifier.isEmpty) {
      CustomSnackBar.show(
        context: context,
        message: 'Enter your email address or employee ID.',
        isError: true,
      );
      return;
    }
    final bool requested = await context.read<AuthCubit>().requestPasswordReset(
      identifier,
    );
    if (mounted && requested) context.go(AppRoutes.resetPassword);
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
              const AuthBackBar(title: 'Back to sign in'),
              SizedBox(height: 53.h),
              const AuthBrand(),
              SizedBox(height: 42.h),
              Text(
                'Reset your password',
                style: FontStyles.sansBold(
                  context,
                  fontSize: 26.sp,
                  color: context.colors.onBackground,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Enter the email address or employee ID linked to your\ncompany account. We’ll send the next steps if it’s\nregistered.',
                style: FontStyles.sansRegular(
                  context,
                  fontSize: 13.sp,
                  color: context.colors.textSecondary,
                  height: 1.45,
                ),
              ),
              SizedBox(height: 27.h),
              const AuthLabel(label: 'Email address or employee ID'),
              SizedBox(height: 6.h),
              AuthTextField(
                controller: _emailController,
                hint: 'login.emailHint'.tr(),
              ),
              SizedBox(height: 27.h),
              AuthButton(
                label: 'Send reset instructions',
                isLoading: isSubmitting,
                onPressed: _submit,
              ),
              SizedBox(height: 48.h),
              Text(
                'For security, we won’t reveal whether an account exists.',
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
