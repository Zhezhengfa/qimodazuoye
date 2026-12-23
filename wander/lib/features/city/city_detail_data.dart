import '../../core/travel_images.dart';

/// P3 城市详情的本地演示资料。
///
/// 城市包仍可覆盖东京资料；京都、巴黎当前使用内置摘要数据，
/// 所有展示文案均通过 i18n key 读取。
class CityProfile {
  const CityProfile({
    required this.cityKey,
    required this.nameKey,
    required this.romaKey,
    required this.langKey,
    required this.timezoneKey,
    required this.currencyKey,
    required this.packLabelKey,
    required this.favoriteId,
    required this.imageAsset,
    this.packId,
  });

  factory CityProfile.forKey(String? key) {
    switch (key) {
      case 'city_kyoto':
        return CityProfile(
          cityKey: 'city_kyoto',
          nameKey: 'city_kyoto',
          romaKey: 'kyoto_roma',
          langKey: 'c_lang',
          timezoneKey: 'c_tz',
          currencyKey: 'c_cur',
          packLabelKey: 'pack_builtin',
          favoriteId: 'city_kyoto',
          imageAsset: TravelImages.cityKyoto,
        );
      case 'city_paris':
        return CityProfile(
          cityKey: 'city_paris',
          nameKey: 'city_paris',
          romaKey: 'paris_roma',
          langKey: 'paris_lang',
          timezoneKey: 'paris_tz',
          currencyKey: 'paris_cur',
          packLabelKey: 'pack_builtin',
          favoriteId: 'city_paris',
          imageAsset: TravelImages.cityParis,
        );
      case 'city_tokyo':
      case 'my_city':
      case 'city_name':
      default:
        return CityProfile(
          cityKey: 'city_name',
          nameKey: 'city_name',
          romaKey: 'city_roma',
          langKey: 'c_lang',
          timezoneKey: 'c_tz',
          currencyKey: 'c_cur',
          packLabelKey: 'c_pack',
          favoriteId: 'city_tokyo',
          imageAsset: TravelImages.cityTokyo,
          packId: 'tokyo',
        );
    }
  }

  final String cityKey;
  final String nameKey;
  final String romaKey;
  final String langKey;
  final String timezoneKey;
  final String currencyKey;
  final String packLabelKey;
  final String favoriteId;
  final String imageAsset;
  final String? packId;
}

/// 城市内景点的本地数据结构。
class CitySpotSeed {
  const CitySpotSeed({
    required this.id,
    required this.titleKey,
    required this.localKey,
    required this.romaKey,
    required this.hoursKey,
    required this.categoryKey,
    required this.tagKey,
    required this.addressKey,
    required this.descriptionKeys,
    this.filterKey,
    this.latitude,
    this.longitude,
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
  final String? filterKey;
  final num? latitude;
  final num? longitude;
}

class CityDetailCatalog {
  const CityDetailCatalog._();

  static const String foodFilter = 'food';
  static const String mustFilter = 'must';

  static List<CitySpotSeed> spotsFor(String cityKey) {
    switch (cityKey) {
      case 'city_kyoto':
        return _kyotoSpots;
      case 'city_paris':
        return _parisSpots;
      case 'city_name':
      case 'city_tokyo':
      case 'my_city':
      default:
        return _tokyoSpots;
    }
  }

  static const List<CitySpotSeed> _tokyoSpots = [
    CitySpotSeed(
      id: 'spot_demo_kyoto_1',
      titleKey: 'spot1',
      localKey: 'p5_local',
      romaKey: 'p5_roma',
      hoursKey: 'spot1_hours',
      categoryKey: 'spot1_cat',
      tagKey: 'tag_free',
      addressKey: 'p5_addr',
      descriptionKeys: ['p5_desc1', 'p5_desc2', 'p5_desc3'],
      filterKey: mustFilter,
      latitude: 35.7148,
      longitude: 139.7967,
    ),
    CitySpotSeed(
      id: 'spot_demo_tokyo_2',
      titleKey: 'spot2',
      localKey: 'spot2_local',
      romaKey: 'spot2_roma',
      hoursKey: 'spot2_hours',
      categoryKey: 'spot2_cat',
      tagKey: 'tag_must',
      addressKey: 'spot2_addr',
      descriptionKeys: ['spot2_desc'],
      filterKey: foodFilter,
      latitude: 35.6655,
      longitude: 139.7707,
    ),
    CitySpotSeed(
      id: 'spot_demo_tokyo_3',
      titleKey: 'spot3',
      localKey: 'spot3_local',
      romaKey: 'spot3_roma',
      hoursKey: 'spot3_hours',
      categoryKey: 'spot3_cat',
      tagKey: 'tag_must',
      addressKey: 'spot3_addr',
      descriptionKeys: ['spot3_desc'],
      filterKey: mustFilter,
      latitude: 35.6595,
      longitude: 139.7004,
    ),
  ];

  static const List<CitySpotSeed> _kyotoSpots = [
    CitySpotSeed(
      id: 'spot_kyoto_fushimi',
      titleKey: 'kyoto_fushimi',
      localKey: 'kyoto_fushimi_local',
      romaKey: 'kyoto_fushimi_roma',
      hoursKey: 'kyoto_fushimi_hours',
      categoryKey: 'spot1_cat',
      tagKey: 'tag_must',
      addressKey: 'kyoto_fushimi_addr',
      descriptionKeys: ['kyoto_fushimi_desc'],
      filterKey: mustFilter,
      latitude: 34.9671,
      longitude: 135.7727,
    ),
    CitySpotSeed(
      id: 'spot_kyoto_kinkaku',
      titleKey: 'kyoto_kinkaku',
      localKey: 'kyoto_kinkaku_local',
      romaKey: 'kyoto_kinkaku_roma',
      hoursKey: 'kyoto_kinkaku_hours',
      categoryKey: 'spot1_cat',
      tagKey: 'tag_free',
      addressKey: 'kyoto_kinkaku_addr',
      descriptionKeys: ['kyoto_kinkaku_desc'],
      latitude: 35.0394,
      longitude: 135.7292,
    ),
    CitySpotSeed(
      id: 'spot_kyoto_nishiki',
      titleKey: 'kyoto_nishiki',
      localKey: 'kyoto_nishiki_local',
      romaKey: 'kyoto_nishiki_roma',
      hoursKey: 'kyoto_nishiki_hours',
      categoryKey: 'spot2_cat',
      tagKey: 'tag_must',
      addressKey: 'kyoto_nishiki_addr',
      descriptionKeys: ['kyoto_nishiki_desc'],
      filterKey: foodFilter,
      latitude: 35.0043,
      longitude: 135.7649,
    ),
  ];

  static const List<CitySpotSeed> _parisSpots = [
    CitySpotSeed(
      id: 'spot_paris_eiffel',
      titleKey: 'paris_eiffel',
      localKey: 'paris_eiffel_local',
      romaKey: 'paris_eiffel_roma',
      hoursKey: 'paris_eiffel_hours',
      categoryKey: 'spot3_cat',
      tagKey: 'tag_must',
      addressKey: 'paris_eiffel_addr',
      descriptionKeys: ['paris_eiffel_desc'],
      filterKey: mustFilter,
      latitude: 48.8584,
      longitude: 2.2945,
    ),
    CitySpotSeed(
      id: 'spot_paris_louvre',
      titleKey: 'paris_louvre',
      localKey: 'paris_louvre_local',
      romaKey: 'paris_louvre_roma',
      hoursKey: 'paris_louvre_hours',
      categoryKey: 'paris_museum_cat',
      tagKey: 'tag_must',
      addressKey: 'paris_louvre_addr',
      descriptionKeys: ['paris_louvre_desc'],
      filterKey: mustFilter,
      latitude: 48.8606,
      longitude: 2.3376,
    ),
    CitySpotSeed(
      id: 'spot_paris_cafe',
      titleKey: 'paris_cafe',
      localKey: 'paris_cafe_local',
      romaKey: 'paris_cafe_roma',
      hoursKey: 'paris_cafe_hours',
      categoryKey: 'food_cat',
      tagKey: 'tag_free',
      addressKey: 'paris_cafe_addr',
      descriptionKeys: ['paris_cafe_desc'],
      filterKey: foodFilter,
      latitude: 48.8542,
      longitude: 2.3323,
    ),
  ];
}
