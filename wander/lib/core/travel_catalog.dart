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

  /// 首页“我的城市”在详情页中对应东京城市资料。
  String get routeKey => nameKey == 'my_city' ? 'city_name' : nameKey;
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
/// 每条短语包含日文原文、罗马音、当前界面释义和所属场景。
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
      id: 'ph1',
      localKey: 'ph1_local',
      romaKey: 'ph1_roma',
      meaningKey: 'ph1_zh',
      groupIndex: 0,
    ),
    PhraseEntry(
      id: 'ph2',
      localKey: 'ph2_local',
      romaKey: 'ph2_roma',
      meaningKey: 'ph2_zh',
      groupIndex: 0,
    ),
    PhraseEntry(
      id: 'ph3',
      localKey: 'ph3_local',
      romaKey: 'ph3_roma',
      meaningKey: 'ph3_zh',
      groupIndex: 0,
    ),
    PhraseEntry(
      id: 'ph4',
      localKey: 'ph4_local',
      romaKey: 'ph4_roma',
      meaningKey: 'ph4_zh',
      groupIndex: 0,
    ),
    PhraseEntry(
      id: 'ph5',
      localKey: 'ph5_local',
      romaKey: 'ph5_roma',
      meaningKey: 'ph5_zh',
      groupIndex: 1,
    ),
    PhraseEntry(
      id: 'ph6',
      localKey: 'ph6_local',
      romaKey: 'ph6_roma',
      meaningKey: 'ph6_zh',
      groupIndex: 1,
    ),
    PhraseEntry(
      id: 'ph7',
      localKey: 'ph7_local',
      romaKey: 'ph7_roma',
      meaningKey: 'ph7_zh',
      groupIndex: 1,
    ),
    PhraseEntry(
      id: 'ph8',
      localKey: 'ph8_local',
      romaKey: 'ph8_roma',
      meaningKey: 'ph8_zh',
      groupIndex: 1,
    ),
    PhraseEntry(
      id: 'ph9',
      localKey: 'ph9_local',
      romaKey: 'ph9_roma',
      meaningKey: 'ph9_zh',
      groupIndex: 2,
    ),
    PhraseEntry(
      id: 'ph10',
      localKey: 'ph10_local',
      romaKey: 'ph10_roma',
      meaningKey: 'ph10_zh',
      groupIndex: 2,
    ),
    PhraseEntry(
      id: 'ph11',
      localKey: 'ph11_local',
      romaKey: 'ph11_roma',
      meaningKey: 'ph11_zh',
      groupIndex: 2,
    ),
    PhraseEntry(
      id: 'ph12',
      localKey: 'ph12_local',
      romaKey: 'ph12_roma',
      meaningKey: 'ph12_zh',
      groupIndex: 2,
    ),
    PhraseEntry(
      id: 'ph13',
      localKey: 'ph13_local',
      romaKey: 'ph13_roma',
      meaningKey: 'ph13_zh',
      groupIndex: 3,
    ),
    PhraseEntry(
      id: 'ph14',
      localKey: 'ph14_local',
      romaKey: 'ph14_roma',
      meaningKey: 'ph14_zh',
      groupIndex: 3,
    ),
    PhraseEntry(
      id: 'ph15',
      localKey: 'ph15_local',
      romaKey: 'ph15_roma',
      meaningKey: 'ph15_zh',
      groupIndex: 3,
    ),
    PhraseEntry(
      id: 'ph16',
      localKey: 'ph16_local',
      romaKey: 'ph16_roma',
      meaningKey: 'ph16_zh',
      groupIndex: 3,
    ),
  ];

  static int get count => phrases.length;
}

class PhraseEntry {
  const PhraseEntry({
    required this.id,
    required this.localKey,
    required this.romaKey,
    required this.meaningKey,
    required this.groupIndex,
  });

  final String id;
  final String localKey;
  final String romaKey;
  final String meaningKey;
  final int groupIndex;
}
