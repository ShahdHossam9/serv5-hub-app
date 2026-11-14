import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:serv5_hub/core/widgets/loading/custom_shimmer.dart';

import 'image_error_placeholder.dart';

class CustomCachedImage extends StatelessWidget {
  const CustomCachedImage({
    super.key,
    this.imageUrl,
    this.height,
    this.width,
    this.borderRadius,
    this.fit,
    this.shape = BoxShape.rectangle,
  });
  final String? imageUrl;
  final double? height;
  final double? width;
  final double? borderRadius;
  final BoxFit? fit;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    final String trimmedUrl = imageUrl?.trim() ?? '';
    if (trimmedUrl.isEmpty) {
      return ImageErrorPlaceholder(
        shape: shape,
        height: height,
        width: width,
        borderRadius: borderRadius,
      );
    }

    final double? effectiveHeight = height == double.infinity
        ? double.infinity
        : height?.h;
    final double? effectiveWidth = width == double.infinity
        ? double.infinity
        : width?.w;
    final BorderRadius? effectiveRadius = shape == BoxShape.rectangle
        ? BorderRadius.circular(borderRadius?.r ?? 12.r)
        : null;

    if (trimmedUrl.startsWith('assets/')) {
      return ClipRRect(
        borderRadius: effectiveRadius ?? BorderRadius.zero,
        child: Image.asset(
          trimmedUrl,
          height: effectiveHeight,
          width: effectiveWidth,
          fit: fit ?? BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => ImageErrorPlaceholder(
            shape: shape,
            height: height,
            width: width,
            borderRadius: borderRadius,
          ),
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: trimmedUrl,
      height: effectiveHeight,
      width: effectiveWidth,
      imageBuilder: (context, imageProvider) => Container(
        decoration: BoxDecoration(
          shape: shape,
          borderRadius: effectiveRadius,
          image: DecorationImage(
            image: imageProvider,
            fit: fit ?? BoxFit.cover,
          ),
        ),
      ),
      placeholder: (context, url) => shape == BoxShape.circle
          ? CustomShimmer.circle(height: height, width: width)
          : CustomShimmer(
              height: height,
              width: width,
              borderRadius: borderRadius,
            ),
      errorWidget: (context, url, error) => ImageErrorPlaceholder(
        shape: shape,
        height: height,
        width: width,
        borderRadius: borderRadius,
      ),
    );
  }
}
