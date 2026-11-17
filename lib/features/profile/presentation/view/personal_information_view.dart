import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/domain/entities/current_user.dart';
import '../../../auth/presentation/manager/auth_cubit.dart';
import '../../../auth/presentation/manager/auth_state.dart';
import '../../../../core/theming/font_styles.dart';
import '../../../../core/utils/extensions/context_extension.dart';

class PersonalInformationView extends StatefulWidget {
  const PersonalInformationView({super.key});

  @override
  State<PersonalInformationView> createState() =>
      _PersonalInformationViewState();
}

class _PersonalInformationViewState extends State<PersonalInformationView> {
  late final TextEditingController _phoneController;
  bool _isEditing = false;
  String _phone = '+966 50 123 4567';

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(text: _phone);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _cancel() {
    _phoneController.text = _phone;
    setState(() => _isEditing = false);
  }

  Future<void> _save() async {
    final String phone = _phoneController.text.trim();
    setState(() {
      _phone = phone;
      _isEditing = false;
    });
    await context.read<AuthCubit>().updateCachedPhone(phone);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('profile.personalInformation'.tr()),
        actions: <Widget>[
          if (!_isEditing)
            IconButton(
              tooltip: 'profile.edit'.tr(),
              onPressed: () => setState(() => _isEditing = true),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(20.w),
        children: <Widget>[
          BlocBuilder<AuthCubit, AuthState>(
            builder: (BuildContext context, AuthState state) {
              final CurrentUser? user = userFromAuthState(state);
              final String phone = user?.profile.phone ?? _phone;
              return Column(
                children: <Widget>[
                  _field(context, 'profile.fullName', user?.name ?? '-'),
                  _field(context, 'profile.email', user?.email ?? '-'),
                  _field(
                    context,
                    'profile.phone',
                    phone,
                    editable: _isEditing,
                    controller: _phoneController,
                  ),
                ],
              );
            },
          ),
          if (_isEditing) ...<Widget>[
            context.gapH(20),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _cancel,
                    child: Text('profile.cancel'.tr()),
                  ),
                ),
                context.gapW(12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _save,
                    child: Text('profile.save'.tr()),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _field(
    BuildContext context,
    String label,
    String value, {
    bool editable = false,
    TextEditingController? controller,
  }) => Padding(
    padding: EdgeInsets.only(bottom: 16.h),
    child: TextFormField(
      controller: controller,
      initialValue: controller == null ? value : null,
      readOnly: !editable,
      style: FontStyles.body(context),
      decoration: InputDecoration(labelText: label.tr()),
    ),
  );
}
