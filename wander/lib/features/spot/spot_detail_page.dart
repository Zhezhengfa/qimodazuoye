import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_state.dart';
import '../../core/favorites.dart';
import '../../core/saved_places.dart';
import '../../core/tokens.dart';
import '../../core/travel_images.dart';
import '../../core/trips.dart';
import '../../ui/travel_image.dart';
import '../map/map_page.dart';

/// 从城市包点位列表进入 P5 时携带的参数。
class SpotDetailArguments {
  const SpotDetailArguments({
    required this.spotId,
    required this.titleKey,
    this.localKey = 'p5_local',
    this.romaKey = 'p5_roma',
    this.tagKey = 'tag_must',
    this.categoryKey = 'spot1_cat',
    this.hoursKey = 'spot1_hours',
    this.addressKey = 'p5_addr',
    this.descriptionKeys = const ['p5_desc1', 'p5_desc2', 'p5_desc3'],
    this.latitude,
    this.longitude,
    this.imagePath,
    this.imageUrl,
  });

  final String spotId;
  final String titleKey;
  final String localKey;
  final String romaKey;
  final String tagKey;
  final String categoryKey;
  final String hoursKey;
  final String addressKey;
  final List<String> descriptionKeys;
  final num? latitude;
  final num? longitude;
  final String? imagePath;
  final String? imageUrl;
}

/// p5 · 点位详情
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P5:START --> 段。
class SpotDetailPage extends StatelessWidget {
  const SpotDetailPage({
    super.key,
    this.spotId = defaultSpotId,
    this.titleKey = 'spot1',
    this.localKey = 'p5_local',
    this.romaKey = 'p5_roma',
    this.tagKey = 'tag_must',
    this.categoryKey = 'spot1_cat',
    this.hoursKey = 'spot1_hours',
    this.addressKey = 'p5_addr',
    this.descriptionKeys = const ['p5_desc1', 'p5_desc2', 'p5_desc3'],
    this.latitude,
    this.longitude,
    this.imagePath,
    this.imageUrl,
  });

  static const route = '/p5';

  /// 默认演示点位 ID；从城市包进入时使用点位 JSON 中的稳定 id。
  static const defaultSpotId = 'spot_demo_kyoto_1';

  final String spotId;
  final String titleKey;
  final String localKey;
  final String romaKey;
  final String tagKey;
  final String categoryKey;
  final String hoursKey;
  final String addressKey;
  final List<String> descriptionKeys;
  final num? latitude;
  final num? longitude;
  final String? imagePath;
  final String? imageUrl;

  static const double _heroHeight = 180;

  @override
  Widget build(BuildContext context) {
    final place = SavedPlace(
      id: spotId,
      titleKey: titleKey,
      localKey: localKey,
      romaKey: romaKey,
      latitude: latitude,
      longitude: longitude,
    );
    final scheme = Theme.of(context).colorScheme;
    final resolvedImagePath = imagePath ??
        TravelImages.spotFor(id: spotId, titleKey: titleKey);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Hero(
                scheme: scheme,
                place: place,
                imagePath: resolvedImagePath,
                imageUrl: imageUrl,
              ),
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
                      '${context.tr(localKey)} · ${context.tr(romaKey)}',
                      style: WType.caption.copyWith(color: scheme.outline),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: WSpace.x3),
                    Row(
                      children: [
                        Flexible(child: _Tag(text: context.tr(tagKey))),
                        const SizedBox(width: WSpace.x2),
                        Flexible(child: _Tag(text: context.tr(categoryKey))),
                        const SizedBox(width: WSpace.x2),
                        Flexible(child: _Tag(text: context.tr(hoursKey))),
                      ],
                    ),
                    const SizedBox(height: WSpace.x4),
                    for (var i = 0; i < descriptionKeys.length; i++) ...[
                      if (i > 0) const SizedBox(height: WSpace.x2),
                      _Paragraph(text: context.tr(descriptionKeys[i])),
                    ],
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
                            context.tr(addressKey),
                            style: WType.body.copyWith(color: scheme.onSurface),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: WSpace.x2),
                        _CopyChip(
                          scheme: scheme,
                          address: context.tr(addressKey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _BottomBar(
        scheme: scheme,
        place: place,
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.scheme,
    required this.place,
    this.imagePath,
    this.imageUrl,
  });

  final ColorScheme scheme;
  final SavedPlace place;
  final String? imagePath;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesScope.of(context);
    final isFav = favorites.isFavorite(place.id);
    return SizedBox(
      height: SpotDetailPage._heroHeight,
      child: Stack(
        children: [
          Positioned.fill(
            child: TravelImage(
              assetPath: imagePath,
              url: imageUrl,
              radius: 0,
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
              onTap: () => favorites.toggle(place),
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
  const _CopyChip({
    required this.scheme,
    required this.address,
  });

  final ColorScheme scheme;
  final String address;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        final tr = context.tr;
        try {
          await Clipboard.setData(ClipboardData(text: address));
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                tr('copied'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          );
        } on Object {
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                tr('copy_failed'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          );
        }
      },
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
  const _BottomBar({required this.scheme, required this.place});

  final ColorScheme scheme;
  final SavedPlace place;

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesScope.of(context);
    final trips = TripScope.of(context);
    final isFav = favorites.isFavorite(place.id);
    final inTrip = trips.contains(place.id);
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
                  onPressed: () => favorites.toggle(place),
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
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await trips.toggle(place);
                    if (!context.mounted) return;
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          context.tr(
                            inTrip ? 'trip_removed' : 'trip_added',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    );
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        inTrip
                            ? Icons.check_circle_outline
                            : Icons.add_circle_outline,
                        size: WSpace.x4,
                      ),
                      const SizedBox(width: WSpace.x1),
                      Flexible(
                        child: Text(
                          context.tr(
                            inTrip ? 'added_trip' : 'add_trip',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: WSpace.x2),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pushNamed(
                    MapPage.route,
                    arguments: MapArguments.fromPlace(place),
                  ),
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
