import 'package:flutter/material.dart';

import '../core/tokens.dart';

/// 城市和景点统一图片组件：支持本地资源、网络图片和加载失败兜底。
class TravelImage extends StatelessWidget {
  const TravelImage({
    super.key,
    this.assetPath,
    this.url,
    this.icon = Icons.image_outlined,
    this.radius = WRadius.r2,
    this.fit = BoxFit.cover,
  });

  final String? assetPath;
  final String? url;
  final IconData icon;
  final double radius;
  final BoxFit fit;

  bool get _hasNetwork => url != null && url!.startsWith('http');

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = Container(
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(icon, color: scheme.outline),
    );

    Widget image = fallback;
    if (_hasNetwork) {
      image = Image.network(
        url!,
        fit: fit,
        errorBuilder: (_, __, ___) => fallback,
      );
    } else if (assetPath != null && assetPath!.isNotEmpty) {
      image = Image.asset(
        assetPath!,
        fit: fit,
        errorBuilder: (_, __, ___) => fallback,
      );
    }

    if (radius <= 0) return image;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: image,
    );
  }
}
