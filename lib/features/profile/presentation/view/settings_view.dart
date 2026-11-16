import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/theming/app_colors_extension.dart';
import '../../../../core/theming/font_styles.dart';
import '../../../../core/utils/extensions/context_extension.dart';

Future<void> showLanguagePicker(BuildContext context) async {
  final String? language = await showModalBottomSheet<String>(
    context: context,
    builder: (BuildContext context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final (String, String) option in <(String, String)>[
            ('en', 'settings.english'),
            ('ar', 'settings.arabic'),
          ])
            ListTile(
              title: Text(option.$2.tr()),
              trailing: context.locale.languageCode == option.$1
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () => Navigator.pop(context, option.$1),
            ),
        ],
      ),
    ),
  );
  if (language != null && context.mounted) {
    await context.setLocale(Locale(language));
  }
}

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final Map<String, bool> _preferences = <String, bool>{
    'attendance': true,
    'tasks': true,
    'requests': false,
    'announcements': true,
  };

  Future<void> _selectLanguage() async {
    await showLanguagePicker(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('profile.settings'.tr())),
      body: ListView(
        padding: EdgeInsets.all(20.w),
        children: <Widget>[
          _heading(context, 'settings.language'),
          _tile(
            context,
            Icons.language_rounded,
            'settings.language',
            trailing: context.locale.languageCode == 'ar'
                ? 'settings.arabic'.tr()
                : 'settings.english'.tr(),
            onTap: _selectLanguage,
          ),
          context.gapH(22),
          _heading(context, 'profile.notificationPreferences'),
          for (final (String key, String title) in <(String, String)>[
            ('attendance', 'settings.attendance'),
            ('tasks', 'settings.tasks'),
            ('requests', 'settings.requests'),
            ('announcements', 'settings.announcements'),
          ])
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(title.tr(), style: FontStyles.body(context)),
              value: _preferences[key]!,
              onChanged: (bool value) =>
                  setState(() => _preferences[key] = value),
            ),
          context.gapH(22),
          _heading(context, 'profile.aboutApp'),
          _tile(
            context,
            Icons.info_outline_rounded,
            'settings.appName',
            trailing: 'Serv5 Hub',
          ),
          _tile(
            context,
            Icons.tag_rounded,
            'settings.version',
            trailing: '1.0.0 (1)',
          ),
          _tile(
            context,
            Icons.build_outlined,
            'settings.build',
            trailing: 'Flutter',
          ),
        ],
      ),
    );
  }

  Widget _heading(BuildContext context, String text) => Padding(
    padding: EdgeInsets.only(bottom: 8.h),
    child: Text(text.tr(), style: FontStyles.sectionTitle(context)),
  );

  Widget _tile(
    BuildContext context,
    IconData icon,
    String title, {
    String? trailing,
    VoidCallback? onTap,
  }) => ListTile(
    contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
    leading: Icon(icon, color: context.colors.primary),
    title: Text(title.tr(), style: FontStyles.body(context)),
    trailing: trailing == null
        ? const Icon(Icons.chevron_right_rounded)
        : Text(trailing, style: FontStyles.caption(context)),
    onTap: onTap,
  );
}
