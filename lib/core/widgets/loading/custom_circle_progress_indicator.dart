import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:serv5_hub/core/utils/extensions/context_extension.dart';

class CustomCircleProgressIndicator extends StatelessWidget {
  const CustomCircleProgressIndicator({
    super.key,
    this.size,
    this.color,
    this.strokeWidth = 3.0,
  });
  final double? size;
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: size ?? 40.h,
        width: size ?? 40.h,
        child: CircularProgressIndicator(
          strokeWidth: strokeWidth,
          color: color ?? context.customColors.primary,
          strokeCap: StrokeCap.round,
        ),
      ),
    );
  }
}
