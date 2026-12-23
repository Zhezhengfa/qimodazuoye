import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/favorites.dart';
import '../../core/tokens.dart';

/// 从城市包点位列表进入 P5 时携带的参数。
class SpotDetailArguments {
  const SpotDetailArguments({
    required this.spotId,
    required this.titleKey,
  });

  final String spotId;
  final String titleKey;
}

/// p5 · 点位详情
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P5:START --> 段。
class SpotDetailPage extends StatelessWidget {
  const SpotDetailPage({
    super.key,
    this.spotId = defaultSpotId,
    this.titleKey = 'spot1',
  });

  static const route = '/p5';

  /// 默认演示点位 ID；从城市包进入时使用点位 JSON 中的稳定 id。
  static const defaultSpotId = 'spot_demo_kyoto_1';

  final String spotId;
  final String titleKey;

  static const double _heroHeight = 180;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Hero(scheme: scheme, spotId: spotId),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  WSize.pagePadding,
                  0,
                  WSize.pagePadding,
                  WSpace.x5,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: WSpace.x4),
                    Text(
                      context.tr(titleKey),
                      style: WType.h1.copyWith(color: scheme.onSurface),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: WSpace.x1),
                    Text(
                      '${context.tr('p5_local')} · ${context.tr('p5_roma')}',
                      style: WType.caption.copyWith(color: scheme.outline),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: WSpace.x3),
                    Row(
                      children: [
                        Flexible(child: _Tag(text: context.tr('tag_must'))),
                        const SizedBox(width: WSpace.x2),
                        Flexible(child: _Tag(text: context.tr('spot1_cat'))),
                        const SizedBox(width: WSpace.x2),
                        Flexible(child: _Tag(text: context.tr('spot1_hours'))),
                      ],
                    ),
                    const SizedBox(height: WSpace.x4),
                    _Paragraph(text: context.tr('p5_desc1')),
                    const SizedBox(height: WSpace.x2),
                    _Paragraph(text: context.tr('p5_desc2')),
                    const SizedBox(height: WSpace.x2),
                    _Paragraph(text: context.tr('p5_desc3')),
                    const SizedBox(height: WSpace.x5),
                    Text(
                      context.tr('howto'),
                      style: WType.title.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: WSpace.x2),
                    Row(
                      children: [
                        Container(
                          width: WSpace.x6,
                          height: WSpace.x6,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(WRadius.r2),
                          ),
                          child: Icon(
                            Icons.place_outlined,
                            size: WSpace.x4,
                            color: scheme.secondary,
                          ),
                        ),
                        const SizedBox(width: WSpace.x2),
                        Expanded(
                          child: Text(
                            context.tr('p5_addr'),
                            style: WType.body.copyWith(color: scheme.onSurface),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: WSpace.x2),
                        _CopyChip(scheme: scheme),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar:
          _BottomBar(scheme: scheme, spotId: spotId),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.scheme, required this.spotId});

  final ColorScheme scheme;
  final String spotId;

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesScope.of(context);
    final isFav = favorites.isFavorite(spotId);
    return SizedBox(
      height: SpotDetailPage._heroHeight,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              color: scheme.surfaceContainerHighest,
              alignment: Alignment.center,
              child: Icon(
                Icons.image_outlined,
                size: WSpace.x6 * 2,
                color: scheme.outline,
              ),
            ),
          ),
          Positioned(
            top: WSpace.x2,
            left: WSpace.x2,
            child: _RoundIcon(
              scheme: scheme,
              icon: Icons.arrow_back,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
          Positioned(
            top: WSpace.x2,
            right: WSpace.x2,
            child: _RoundIcon(
              scheme: scheme,
              icon: isFav ? Icons.star : Icons.star_border,
              color: scheme.primary,
              onTap: () => favorites.toggle(spotId),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.scheme,
    required this.icon,
    required this.onTap,
    this.color,
  });

  final ColorScheme scheme;
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: scheme.surface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(WSpace.x2),
          child: Icon(icon, size: WSpace.x5, color: color ?? scheme.onSurface),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WSpace.x2,
        vertical: WSpace.x1,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(WRadius.pill),
      ),
      child: Text(
        text,
        style: WType.caption.copyWith(color: scheme.onSurface),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: WType.body.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}

class _CopyChip extends StatelessWidget {
  const _CopyChip({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {},
      style: TextButton.styleFrom(
        minimumSize: Size.zero,
        padding: const EdgeInsets.symmetric(
          horizontal: WSpace.x3,
          vertical: WSpace.x1,
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: scheme.onSurface,
        shape: StadiumBorder(side: BorderSide(color: scheme.outline)),
        textStyle: WType.caption,
      ),
      child: Text(
        context.tr('copy'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.scheme, required this.spotId});

  final ColorScheme scheme;
  final String spotId;

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesScope.of(context);
    final isFav = favorites.isFavorite(spotId);
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            WSize.pagePadding,
            WSpace.x3,
            WSize.pagePadding,
            WSpace.x3,
          ),
          child: Row(
            children: [
              SizedBox(
                width: WSize.tab,
                child: OutlinedButton(
                  onPressed: () => favorites.toggle(spotId),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size.fromHeight(WSize.button),
                  ),
                  child: Icon(
                    isFav ? Icons.star : Icons.star_border,
                    size: WSpace.x5,
                    color: scheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: WSpace.x2),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  child: Text(
                    context.tr('add_trip'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: WSpace.x2),
              Expanded(
                child: FilledButton(
                  onPressed: () {},
                  child: Text(
                    context.tr('nav'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
