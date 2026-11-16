import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/theming/font_styles.dart';

enum LegalDetailType { privacy, terms }

class LegalDetailView extends StatelessWidget {
  const LegalDetailView({super.key, required this.type});
  final LegalDetailType type;

  @override
  Widget build(BuildContext context) {
    final bool isPrivacy = type == LegalDetailType.privacy;
    final String title = isPrivacy ? 'profile.privacyPolicy' : 'profile.terms';
    final String content = isPrivacy
        ? 'legal.privacyPlaceholder'
        : 'legal.termsPlaceholder';
    return Scaffold(
      appBar: AppBar(title: Text(title.tr())),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Text(
          content.tr(),
          style: FontStyles.body(context).copyWith(height: 1.7),
        ),
      ),
    );
  }
}
