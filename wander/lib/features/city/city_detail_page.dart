import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/data/network.dart';
import '../../core/data/packs.dart';
import '../../core/favorites.dart';
import '../../core/geo.dart';
import '../../core/tokens.dart';
import '../../core/travel_images.dart';
import 'city_detail_data.dart';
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
  const CityDetailPage({super.key, this.cityKey});

  static const route = '/p3';
  static const defaultCityKey = 'city_name';
  static const cityFavoriteId = 'city_tokyo';

  /// 头图展开高度（屏内常量，与 P1 插画 300 同类，非通用令牌）。
  static const double _heroHeight = 160;

  final String? cityKey;

  @override
  State<CityDetailPage> createState() => _CityDetailPageState();
}

class CityDetailArguments {
  const CityDetailArguments({required this.cityKey});

  final String cityKey;
}

class _CityDetailPageState extends State<CityDetailPage> {
  PackController? _packs;
  CityPackContent? _packContent;
  CityProfile? _profile;
  bool _loadingPack = false;
  int _categoryIndex = 0;

  String get _requestedCityKey {
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    if (routeArgs is CityDetailArguments) return routeArgs.cityKey;
    return widget.cityKey ?? CityDetailPage.defaultCityKey;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final requestedKey = _requestedCityKey;
    final profile = CityProfile.forKey(requestedKey);
    if (_profile?.cityKey != profile.cityKey) {
      _profile = profile;
      _categoryIndex = 0;
      _packContent = null;
      _loadingPack = false;
    }

    final controller = ServicesScope.of(context).packs;
    if (!identical(controller, _packs)) {
      _packs?.removeListener(_onPackChanged);
      _packs = controller..addListener(_onPackChanged);
    }
    _maybeLoadPack();
  }

  @override
  void dispose() {
    _packs?.removeListener(_onPackChanged);
    super.dispose();
  }

  void _onPackChanged() {
    if (!mounted) return;
    final packId = _profile?.packId;
    if (packId == null) return;
    final state = _packs?.state(packId) ?? const PackState();
    if (state.status == PackStatus.installed) {
      _maybeLoadPack();
    } else if (state.status == PackStatus.idle) {
      setState(() => _packContent = null);
    }
  }

  Future<void> _maybeLoadPack() async {
    final packId = _profile?.packId;
    if (packId == null || _loadingPack) return;
    if (_packs?.state(packId).metadata == null) return;

    _loadingPack = true;
    try {
      final content = await _packs?.loadContent(packId);
      if (mounted && content != null) {
        setState(() => _packContent = content);
      }
    } finally {
      _loadingPack = false;
    }
  }

  List<_SpotViewModel> _spotViewModels() {
    final profile = _profile ?? CityProfile.forKey(widget.cityKey);
    final packSpots = _packContent?.spots ?? const <CityPackSpot>[];
    if (profile.packId != null && packSpots.isNotEmpty) {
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
                  ) ??
                  profile.imageAsset,
              filterKey: spot.filterKey,
            ),
          )
          .toList();
    }

    return CityDetailCatalog.spotsFor(profile.cityKey)
        .map(
          (spot) => _SpotViewModel(
            id: spot.id,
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
            imagePath: TravelImages.spotFor(
                  id: spot.id,
                  titleKey: spot.titleKey,
                ) ??
                profile.imageAsset,
            filterKey: spot.filterKey,
          ),
        )
        .toList();
  }

  List<_SpotViewModel> _visibleSpots(List<_SpotViewModel> spots) {
    switch (_categoryIndex) {
      case 1:
        return spots
            .where(
              (spot) =>
                  spot.filterKey == CityDetailCatalog.mustFilter ||
                  spot.tagKey == 'tag_must',
            )
            .toList();
      case 2:
        return spots
            .where(
              (spot) =>
                  spot.filterKey == CityDetailCatalog.foodFilter ||
                  spot.categoryKey == 'food_cat' ||
                  spot.categoryKey == 'spot2_cat' ||
                  spot.tagKey == 'tag_food',
            )
            .toList();
      default:
        return spots;
    }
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

  void _openMap() {
    final stops = _spotViewModels()
        .where((spot) => spot.latitude != null && spot.longitude != null)
        .map(
          (spot) => MapStop(
            id: spot.id,
            titleKey: spot.titleKey,
            localKey: spot.localKey,
            romaKey: spot.romaKey,
            point: GeoPoint(
              spot.latitude!.toDouble(),
              spot.longitude!.toDouble(),
            ),
          ),
        )
        .toList();

    Navigator.of(context).pushNamed(
      MapPage.route,
      arguments: MapArguments(initialStops: stops),
    );
  }

  void _to(String route) => Navigator.of(context).pushNamed(route);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tr = context.tr;
    final profile = _profile ?? CityProfile.forKey(widget.cityKey);
    final favorites = FavoritesScope.of(context);
    final isCityFavorite = favorites.isFavorite(profile.favoriteId);
    final allSpots = _spotViewModels();
    final spots = _visibleSpots(allSpots);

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
                onTap: () => favorites.toggle(profile.favoriteId),
              ),
              const SizedBox(width: WSpace.x2),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: _HeroImage(
                name: tr(profile.nameKey),
                roma: tr(profile.romaKey),
                imagePath: profile.imageAsset,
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
                _InfoChipsRow(
                  langKey: profile.langKey,
                  timezoneKey: profile.timezoneKey,
                  currencyKey: profile.currencyKey,
                  packLabelKey: profile.packLabelKey,
                  packId: profile.packId,
                ),
                const SizedBox(height: WSpace.x4),
                _QuickActionsRow(
                  onMap: _openMap,
                  onPhrase: () => _to(PhraseCardPage.route),
                  onTools: () => _to(ToolsPage.route),
                ),
                const SizedBox(height: WSpace.x4),
                _CategoryTabs(
                  selectedIndex: _categoryIndex,
                  onChanged: (index) => setState(() => _categoryIndex = index),
                ),
                const SizedBox(height: WSpace.x2),
                if (spots.isEmpty)
                  const _CategoryEmpty()
                else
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
    this.filterKey,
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
  final String? filterKey;
}
