import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/data/network.dart';
import '../../core/data/packs.dart';
import '../../core/favorites.dart';
import '../../core/tokens.dart';
import '../../core/travel_images.dart';
import '../../ui/travel_image.dart';
import '../map/map_page.dart';
import '../packs/offline_packs_page.dart';
import '../phrase/phrase_card_page.dart';
import '../spot/spot_detail_page.dart';
import '../tools/tools_page.dart';
import '../../ui/w_bottom_nav.dart';

part 'widgets/city_widgets.dart';

/// P3 · 城市详情
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P3:START --> 段。
/// 颜色取 Theme.of(context).colorScheme；尺寸/间距/圆角/字级取 tokens.dart。
class CityDetailPage extends StatefulWidget {
  const CityDetailPage({super.key});

  static const route = '/p3';
  static const cityFavoriteId = 'city_tokyo';

  /// 头图展开高度（屏内常量，与 P1 插画 300 同类，非通用令牌）。
  static const double _heroHeight = 160;

  @override
  State<CityDetailPage> createState() => _CityDetailPageState();
}

class _CityDetailPageState extends State<CityDetailPage> {
  PackController? _packs;
  CityPackContent? _packContent;
  bool _loadingPack = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = ServicesScope.of(context).packs;
    if (identical(controller, _packs)) return;

    _packs?.removeListener(_onPackChanged);
    _packs = controller..addListener(_onPackChanged);
    _maybeLoadPack();
  }

  @override
  void dispose() {
    _packs?.removeListener(_onPackChanged);
    super.dispose();
  }

  void _onPackChanged() {
    if (!mounted) return;
    final state =
        _packs?.state(OfflinePacksPage.tokyoPackId) ?? const PackState();
    if (state.status == PackStatus.installed) {
      _maybeLoadPack();
    } else if (state.status == PackStatus.idle) {
      setState(() => _packContent = null);
    }
  }

  Future<void> _maybeLoadPack() async {
    if (_loadingPack) return;
    final id = OfflinePacksPage.tokyoPackId;
    if (_packs?.state(id).metadata == null) return;

    _loadingPack = true;
    try {
      final content = await _packs?.loadContent(id);
      if (mounted && content != null) {
        setState(() => _packContent = content);
      }
    } finally {
      _loadingPack = false;
    }
  }

  List<_SpotViewModel> _spotViewModels() {
    final packSpots = _packContent?.spots ?? const <CityPackSpot>[];
    if (packSpots.isNotEmpty) {
      return packSpots
          .map(
            (spot) => _SpotViewModel(
              id: spot.id,
              titleKey: spot.nameKey,
              localKey: spot.localKey,
              romaKey: spot.romaKey,
              hoursKey: spot.hoursKey,
              categoryKey: spot.categoryKey,
              tagKey: spot.tagKey,
              addressKey: spot.addressKey,
              descriptionKeys: spot.descriptionKeys,
              latitude: spot.latitude,
              longitude: spot.longitude,
              imageUrl: spot.imageUrl,
              imagePath: spot.imageAsset ??
                  TravelImages.spotFor(
                    id: spot.id,
                    titleKey: spot.nameKey,
                  ),
            ),
          )
          .toList();
    }

    return [
      _SpotViewModel(
        id: SpotDetailPage.defaultSpotId,
        titleKey: 'spot1',
        localKey: 'p5_local',
        romaKey: 'p5_roma',
        hoursKey: 'spot1_hours',
        categoryKey: 'spot1_cat',
        tagKey: 'tag_free',
        addressKey: 'p5_addr',
        descriptionKeys: ['p5_desc1', 'p5_desc2', 'p5_desc3'],
        imagePath: TravelImages.spotFor(
          id: SpotDetailPage.defaultSpotId,
          titleKey: 'spot1',
        ),
      ),
      _SpotViewModel(
        id: 'spot_demo_tokyo_2',
        titleKey: 'spot2',
        localKey: 'spot2_local',
        romaKey: 'spot2_roma',
        hoursKey: 'spot2_hours',
        categoryKey: 'spot2_cat',
        tagKey: 'tag_must',
        addressKey: 'spot2_addr',
        descriptionKeys: ['spot2_desc'],
        imagePath: TravelImages.spotFor(
          id: 'spot_demo_tokyo_2',
          titleKey: 'spot2',
        ),
      ),
      _SpotViewModel(
        id: 'spot_demo_tokyo_3',
        titleKey: 'spot3',
        localKey: 'spot3_local',
        romaKey: 'spot3_roma',
        hoursKey: 'spot3_hours',
        categoryKey: 'spot3_cat',
        tagKey: 'tag_must',
        addressKey: 'spot3_addr',
        descriptionKeys: ['spot3_desc'],
        imagePath: TravelImages.spotFor(
          id: 'spot_demo_tokyo_3',
          titleKey: 'spot3',
        ),
      ),
    ];
  }

  void _openSpot(_SpotViewModel spot) {
    Navigator.of(context).pushNamed(
      SpotDetailPage.route,
      arguments: SpotDetailArguments(
        spotId: spot.id,
        titleKey: spot.titleKey,
        localKey: spot.localKey,
        romaKey: spot.romaKey,
        hoursKey: spot.hoursKey,
        categoryKey: spot.categoryKey,
        tagKey: spot.tagKey,
        addressKey: spot.addressKey,
        descriptionKeys: spot.descriptionKeys,
        latitude: spot.latitude,
        longitude: spot.longitude,
        imagePath: spot.imagePath,
        imageUrl: spot.imageUrl,
      ),
    );
  }

  void _to(String route) => Navigator.of(context).pushNamed(route);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tr = context.tr;
    final favorites = FavoritesScope.of(context);
    final isCityFavorite =
        favorites.isFavorite(CityDetailPage.cityFavoriteId);
    final spots = _spotViewModels();

    return Scaffold(
      backgroundColor: scheme.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: CityDetailPage._heroHeight,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            backgroundColor: scheme.surface,
            leading: _CircleIconButton(
              icon: Icons.arrow_back,
              onTap: () => Navigator.of(context).maybePop(),
            ),
            actions: [
              _CircleIconButton(
                icon: isCityFavorite ? Icons.star : Icons.star_border,
                color: scheme.primary,
                onTap: () => favorites.toggle(CityDetailPage.cityFavoriteId),
              ),
              const SizedBox(width: WSpace.x2),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: _HeroImage(
                name: tr('city_name'),
                roma: tr('city_roma'),
                imagePath: TravelImages.cityTokyo,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              WSize.pagePadding, 0, WSize.pagePadding, WSpace.x5,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: WSpace.x4),
                const _InfoChipsRow(),
                const SizedBox(height: WSpace.x4),
                _QuickActionsRow(
                  onMap: () => _to(MapPage.route),
                  onPhrase: () => _to(PhraseCardPage.route),
                  onTools: () => _to(ToolsPage.route),
                ),
                const SizedBox(height: WSpace.x4),
                const _CategoryTabs(),
                for (var i = 0; i < spots.length; i++)
                  _SpotTile(
                    title: tr(spots[i].titleKey),
                    hours: tr(spots[i].hoursKey),
                    cat: tr(spots[i].categoryKey),
                    tag: tr(spots[i].tagKey),
                    imagePath: spots[i].imagePath,
                    imageUrl: spots[i].imageUrl,
                    divided: i < spots.length - 1,
                    onTap: () => _openSpot(spots[i]),
                  ),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const WBottomNav(currentIndex: 1),
    );
  }
}

class _SpotViewModel {
  const _SpotViewModel({
    required this.id,
    required this.titleKey,
    required this.localKey,
    required this.romaKey,
    required this.hoursKey,
    required this.categoryKey,
    required this.tagKey,
    required this.addressKey,
    required this.descriptionKeys,
    this.latitude,
    this.longitude,
    this.imagePath,
    this.imageUrl,
  });

  final String id;
  final String titleKey;
  final String localKey;
  final String romaKey;
  final String hoursKey;
  final String categoryKey;
  final String tagKey;
  final String addressKey;
  final List<String> descriptionKeys;
  final num? latitude;
  final num? longitude;
  final String? imagePath;
  final String? imageUrl;
}
