import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:serv5_hub/core/utils/extensions/context_extension.dart';

class CustomLoadingOverlay extends StatelessWidget {
  const CustomLoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
  });
  final bool isLoading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
            child: Container(
              color: context.customColors.scrim.withValues(alpha: 0.3),
              child: Center(
                child: CircularProgressIndicator(
                  color: context.customColors.primary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
