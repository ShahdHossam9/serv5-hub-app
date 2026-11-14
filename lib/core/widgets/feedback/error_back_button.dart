import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:serv5_hub/core/widgets/back_widget.dart';

class ErrorBackButton extends StatelessWidget {
  const ErrorBackButton({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PositionedDirectional(
      top: 50.h,
      start: 16.w,
      child: BackWidget(onTap: onTap),
    );
  }
}
