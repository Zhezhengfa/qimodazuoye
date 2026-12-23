/// 首页内置城市目录。
class CityEntry {
  const CityEntry({
    required this.nameKey,
    this.subtitleKey,
    this.offlineKey,
    this.isMyCity = false,
  });

  final String nameKey;
  final String? subtitleKey;
  final String? offlineKey;
  final bool isMyCity;
}

class CityCatalog {
  const CityCatalog._();

  static const List<CityEntry> entries = [
    CityEntry(
      nameKey: 'my_city',
      subtitleKey: 'weather',
      offlineKey: 'offline_42mb',
      isMyCity: true,
    ),
    CityEntry(nameKey: 'city_kyoto', subtitleKey: 'lang_jp'),
    CityEntry(nameKey: 'city_paris', subtitleKey: 'lang_fr'),
  ];

  static int get count => entries.length;
}

/// P6 短语目录。
///
/// 当前内置内容覆盖四个旅行场景；后续扩展搜索、分组和收藏时继续使用。
class PhraseCatalog {
  const PhraseCatalog._();

  static const List<String> groups = [
    'g_food',
    'g_ask',
    'g_emergency',
    'g_stay',
  ];

  static const List<PhraseEntry> phrases = [
    PhraseEntry(
      localKey: 'ph1_local',
      romaKey: 'ph1_roma',
      meaningKey: 'ph1_zh',
      groupIndex: 0,
    ),
    PhraseEntry(
      localKey: 'ph2_local',
      romaKey: 'ph2_roma',
      meaningKey: 'ph2_zh',
      groupIndex: 0,
    ),
    PhraseEntry(
      localKey: 'ph3_local',
      romaKey: 'ph3_roma',
      meaningKey: 'ph3_zh',
      groupIndex: 0,
    ),
  ];

  static int get count => phrases.length;
}

class PhraseEntry {
  const PhraseEntry({
    required this.localKey,
    required this.romaKey,
    required this.meaningKey,
    required this.groupIndex,
  });

  final String localKey;
  final String romaKey;
  final String meaningKey;
  final int groupIndex;
}
