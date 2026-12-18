import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shimmer/shimmer.dart';

/// Cached network image with a shimmer loading placeholder and fallback icon.
class AppCachedImage extends StatelessWidget {
  const AppCachedImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = 0,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final baseColor = isDark ? const Color(0xFF232834) : const Color(0xFFE5E7EB);
    final highlightColor =
        isDark ? const Color(0xFF2F3646) : const Color(0xFFF3F4F6);

    final Widget fallback = Container(
      width: width,
      height: height,
      color: baseColor.withValues(alpha: 0.4),
      alignment: Alignment.center,
      child: Icon(
        LucideIcons.imageOff,
        color: theme.colorScheme.onSurfaceVariant,
        size: 24,
      ),
    );

    Widget image;
    if (imageUrl.startsWith('data:image')) {
      final commaIndex = imageUrl.indexOf(',');
      if (commaIndex != -1) {
        try {
          final bytes = base64Decode(imageUrl.substring(commaIndex + 1));
          image = Image.memory(
            bytes,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, __, ___) => fallback,
          );
        } catch (_) {
          image = fallback;
        }
      } else {
        image = fallback;
      }
    } else if (imageUrl.isEmpty) {
      image = fallback;
    } else {
      image = CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, __) => Shimmer.fromColors(
          baseColor: baseColor,
          highlightColor: highlightColor,
          child: Container(
            width: width,
            height: height,
            color: baseColor,
          ),
        ),
        errorWidget: (_, __, ___) => fallback,
      );
    }

    if (borderRadius <= 0) return image;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: image,
    );
  }
}
