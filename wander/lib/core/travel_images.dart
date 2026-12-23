/// 课程演示用本地图片映射。
///
/// 图片来自公开网页检索结果，仅用于期末作业演示；正式发布前应替换为
/// 已授权照片、城市包图片或自行生成的插画。
class TravelImages {
  const TravelImages._();

  static const cityTokyo = 'assets/images/cities/tokyo.jpg';
  static const cityKyoto = 'assets/images/cities/kyoto.jpg';
  static const cityParis = 'assets/images/cities/paris.jpg';

  static const spotSensoJi = 'assets/images/spots/senso_ji.jpg';
  static const spotTsukiji = 'assets/images/spots/tsukiji.jpg';
  static const spotShibuya = 'assets/images/spots/shibuya.jpg';
  static const spotFushimi = 'assets/images/spots/fushimi.jpg';
  static const spotKinkaku = 'assets/images/spots/kinkaku.jpg';
  static const spotNishiki = 'assets/images/spots/nishiki.jpg';
  static const spotEiffel = 'assets/images/spots/eiffel.jpg';
  static const spotLouvre = 'assets/images/spots/louvre.jpg';
  static const spotCafeFlore = 'assets/images/spots/cafe_flore.jpg';

  static const Map<String, String> _cityAssets = {
    'my_city': cityTokyo,
    'city_name': cityTokyo,
    'city_tokyo': cityTokyo,
    'city_kyoto': cityKyoto,
    'city_paris': cityParis,
  };

  static const Map<String, String> _spotAssets = {
    'spot1': spotSensoJi,
    'spot2': spotTsukiji,
    'spot3': spotShibuya,
    'spot_demo_kyoto_1': spotSensoJi,
    'spot_demo_tokyo_2': spotTsukiji,
    'spot_demo_tokyo_3': spotShibuya,
    'tokyo_spot_1': spotSensoJi,
    'tokyo_spot_2': spotTsukiji,
    'tokyo_spot_3': spotShibuya,

    'spot_kyoto_fushimi': spotFushimi,
    'kyoto_fushimi': spotFushimi,
    'spot_kyoto_kinkaku': spotKinkaku,
    'kyoto_kinkaku': spotKinkaku,
    'spot_kyoto_nishiki': spotNishiki,
    'kyoto_nishiki': spotNishiki,

    'spot_paris_eiffel': spotEiffel,
    'paris_eiffel': spotEiffel,
    'spot_paris_louvre': spotLouvre,
    'paris_louvre': spotLouvre,
    'spot_paris_cafe': spotCafeFlore,
    'paris_cafe': spotCafeFlore,
  };

  static String? cityForNameKey(String? key) {
    if (key == null) return null;
    return _cityAssets[key] ?? cityTokyo;
  }

  static String? spotFor({String? id, String? titleKey}) {
    if (id != null && _spotAssets[id] != null) return _spotAssets[id];
    if (titleKey != null && _spotAssets[titleKey] != null) {
      return _spotAssets[titleKey];
    }
    return null;
  }
}
