import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wander/app.dart';
import 'package:wander/core/app_state.dart';
import 'package:wander/core/data/network.dart';
import 'package:wander/core/data/pack_file_backend.dart';
import 'package:wander/core/data/packs.dart';
import 'package:wander/core/favorites.dart';
import 'package:wander/core/geo.dart';
import 'package:wander/core/saved_places.dart';
import 'package:wander/core/phrase_favorites.dart';
import 'package:wander/core/phrase_tts.dart';
import 'package:wander/core/theme.dart';
import 'package:wander/core/timezone_cities.dart';
import 'package:wander/core/trips.dart';
import 'package:wander/core/trip_backup_files.dart';
import 'package:wander/core/trip_image_share.dart';
import 'package:wander/core/translation_favorites.dart';
import 'package:wander/features/city/city_detail_page.dart';
import 'package:wander/features/home/home_page.dart';
import 'package:wander/features/map/map_page.dart';
import 'package:wander/features/onboarding/onboarding_page.dart';
import 'package:wander/features/packs/offline_packs_page.dart';
import 'package:wander/features/phrase/phrase_card_page.dart';
import 'package:wander/features/spot/spot_detail_page.dart';
import 'package:wander/features/tools/tools_page.dart';
import 'package:wander/features/currency/currency_page.dart';
import 'package:wander/features/timezone/timezone_page.dart';
import 'package:wander/features/trip/trip_page.dart';
import 'package:wander/features/trip/trip_image_page.dart';
import 'package:wander/features/translate/translate_page.dart';
import 'package:wander/features/translate/translation_favorites_page.dart';
import 'package:wander/features/profile/profile_page.dart';
import 'package:wander/features/saved/saved_places_page.dart';
import 'package:wander/features/settings/settings_page.dart';
import 'package:wander/features/settings/legal_pages.dart';

/// 逐屏布局冒烟测试。每实现一屏，往 pages 里加一条。
/// 覆盖三种语言 × 两种字号，专门抓「英文标签变长后溢出」这类问题。
void main() {
  const pages = <String, Widget>{
    'P1 引导': OnboardingPage(),
    'P2 首页': HomePage(),
    'P3 城市详情': CityDetailPage(),
    'P4 地图': MapPage(),
    'P5 点位详情': SpotDetailPage(),
    'P6 短语卡': PhraseCardPage(),
    'P7 工具中心': ToolsPage(),
    'P8 汇率': CurrencyPage(),
    'P9 时区': TimezonePage(),
    'P10 翻译': TranslatePage(),
    'P11 我的': ProfilePage(),
    'P12 设置与关于': SettingsPage(),
    'P13 离线包': OfflinePacksPage(),
    'P14 行程': TripPage(),
  };

  final langs = ['zh', 'en', 'ko'];

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  for (final entry in pages.entries) {
    for (final lang in langs) {
      testWidgets('${entry.key} · $lang · 1.0x 无布局异常', (tester) async {
        await _pump(tester, entry.value, lang, 1.0);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('${entry.key} · en · 1.3x 放大字号无布局异常', (tester) async {
      await _pump(tester, entry.value, 'en', 1.3);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('P5 收藏切换：两个星标联动并写入本地', (tester) async {
    final pump = await _pump(tester, const SpotDetailPage(), 'zh', 1.0);
    final favorites = pump.favorites;

    expect(favorites.isFavorite(SpotDetailPage.defaultSpotId), isFalse);
    expect(find.byIcon(Icons.star_border), findsNWidgets(2));

    await tester.tap(find.byIcon(Icons.star_border).first);
    await tester.pumpAndSettle();

    expect(favorites.count, 1);
    expect(find.byIcon(Icons.star), findsNWidgets(2));

    final prefs = await SharedPreferences.getInstance();
    final storedIds = _storedPlaceIds(
      prefs.getStringList(FavoritesModel.storageKey),
    );
    expect(storedIds, {SpotDetailPage.defaultSpotId});

    await tester.tap(find.byIcon(Icons.star).first);
    await tester.pumpAndSettle();
    expect(favorites.count, 0);
  });

  testWidgets('P5 已收藏时 P11 统计显示真实数量', (tester) async {
    final favorites = FavoritesModel(
      initialIds: {SpotDetailPage.defaultSpotId},
    );
    await _pump(tester, const ProfilePage(), 'zh', 1.0, favorites: favorites);

    expect(find.text('1'), findsWidgets);
  });

  testWidgets('P2 搜索过滤：跨语言命中、空结果、清空恢复', (tester) async {
    await _pump(tester, const HomePage(), 'zh', 1.0);

    expect(find.text('京都'), findsOneWidget);
    expect(find.text('巴黎'), findsOneWidget);

    // 界面是中文，但输入英文 Tokyo 也应通过三语索引命中「东京」。
    await tester.enterText(find.byType(TextField), 'Tokyo');
    await tester.pumpAndSettle();
    expect(find.text('东京'), findsOneWidget);
    expect(find.text('京都'), findsNothing);
    expect(find.text('巴黎'), findsNothing);

    await tester.enterText(find.byType(TextField), 'not-a-city');
    await tester.pumpAndSettle();
    expect(find.text('没有找到匹配的城市'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.cancel));
    await tester.pumpAndSettle();
    expect(find.text('京都'), findsOneWidget);
    expect(find.text('巴黎'), findsOneWidget);
  });

  testWidgets('P3 城市收藏星标写入本地', (tester) async {
    final pump = await _pump(tester, const CityDetailPage(), 'zh', 1.0);

    expect(find.byIcon(Icons.star_border), findsOneWidget);
    await tester.tap(find.byIcon(Icons.star_border));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.star), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(
      _storedPlaceIds(prefs.getStringList(FavoritesModel.storageKey)),
      contains(CityDetailPage.cityFavoriteId),
    );
    expect(pump.favorites.isFavorite(CityDetailPage.cityFavoriteId), isTrue);
  });

  testWidgets('P3 京都详情使用京都资料而不是东京默认数据', (tester) async {
    await _pump(
      tester,
      const CityDetailPage(cityKey: 'city_kyoto'),
      'zh',
      1.0,
    );

    expect(find.text('京都'), findsOneWidget);
    expect(find.text('伏见稻荷大社'), findsOneWidget);
    expect(find.text('金阁寺'), findsOneWidget);
    expect(find.text('浅草寺'), findsNothing);
  });

  testWidgets('P3 巴黎详情使用巴黎资料', (tester) async {
    await _pump(
      tester,
      const CityDetailPage(cityKey: 'city_paris'),
      'zh',
      1.0,
    );

    expect(find.text('巴黎'), findsOneWidget);
    expect(find.text('埃菲尔铁塔'), findsOneWidget);
    expect(find.text('卢浮宫'), findsOneWidget);
    expect(find.text('浅草寺'), findsNothing);
  });

  testWidgets('P3 美食分类只显示可食用/市场点位', (tester) async {
    await _pump(tester, const CityDetailPage(), 'zh', 1.0);

    expect(find.text('浅草寺'), findsOneWidget);
    expect(find.text('涩谷十字路口'), findsOneWidget);

    await tester.tap(find.text('美食'));
    await tester.pumpAndSettle();

    expect(find.text('筑地市场'), findsOneWidget);
    expect(find.text('浅草寺'), findsNothing);
    expect(find.text('涩谷十字路口'), findsNothing);

    await tester.tap(find.text('筑地市场'));
    await tester.pumpAndSettle();

    expect(find.byType(SpotDetailPage), findsOneWidget);
    expect(find.text('筑地市场'), findsWidgets);
  });

  testWidgets('P3 京都美食分类显示锦市场', (tester) async {
    await _pump(
      tester,
      const CityDetailPage(cityKey: 'city_kyoto'),
      'zh',
      1.0,
    );

    await tester.tap(find.text('美食'));
    await tester.pumpAndSettle();

    expect(find.text('锦市场'), findsOneWidget);
    expect(find.text('伏见稻荷大社'), findsNothing);
  });

  testWidgets('P2 点击京都城市卡进入京都详情', (tester) async {
    await _pump(tester, const HomePage(), 'zh', 1.0);

    await tester.tap(find.text('京都').first);
    await tester.pumpAndSettle();

    expect(find.byType(CityDetailPage), findsOneWidget);
    expect(find.text('伏见稻荷大社'), findsOneWidget);
  });

  testWidgets('P3 已下载城市包时渲染包内点位', (tester) async {
    final indexBody = jsonEncode({
      'packs': [
        {
          'id': 'tokyo',
          'cityKey': 'city_name',
          'version': '1.0.0',
          'updatedAt': '2026-12-23T09:00:00+09:00',
          'sizeBytes': 10,
          'url': 'tokyo.json',
        },
      ],
    });
    final packBody = jsonEncode({
      'id': 'tokyo',
      'version': '1.0.0',
      'spots': [
        {
          'id': 'tokyo_dynamic_spot',
          'nameKey': 'city_kyoto',
          'hoursKey': 'spot1_hours',
          'categoryKey': 'spot1_cat',
          'tagKey': 'tag_free',
        },
      ],
    });
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/index.json')) {
        return http.Response(indexBody, 200);
      }
      return http.Response(packBody, 200);
    });
    final services = AppServices.test(
      client: client,
      packFiles: _InMemoryPackFiles(),
    );

    await _pump(tester, const CityDetailPage(), 'zh', 1.0, services: services);

    await tester.runAsync(() async {
      await services.packs.loadManifest();
      await services.packs.download('tokyo');
      await services.packs.loadContent('tokyo');
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(find.text('京都'), findsOneWidget);
    expect(find.text('浅草寺'), findsNothing);
  });

  testWidgets('P5 接收城市包点位 ID 并收藏该点位', (tester) async {
    final pump = await _pump(
      tester,
      const SpotDetailPage(
        spotId: 'tokyo_dynamic_spot',
        titleKey: 'city_kyoto',
      ),
      'zh',
      1.0,
    );

    expect(find.text('京都'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.star_border).first);
    await tester.pumpAndSettle();

    expect(pump.favorites.isFavorite('tokyo_dynamic_spot'), isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(
      _storedPlaceIds(prefs.getStringList(FavoritesModel.storageKey)),
      contains('tokyo_dynamic_spot'),
    );
  });

  testWidgets('P5 使用城市包详情字段并复制地址', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async => null,
    );

    await _pump(
      tester,
      const SpotDetailPage(
        spotId: 'tokyo_spot_2',
        titleKey: 'spot2',
        localKey: 'spot2_local',
        romaKey: 'spot2_roma',
        categoryKey: 'spot2_cat',
        hoursKey: 'spot2_hours',
        addressKey: 'spot2_addr',
        descriptionKeys: ['spot2_desc'],
      ),
      'zh',
      1.0,
    );

    expect(find.text('筑地市场'), findsOneWidget);
    expect(find.text('筑地场外市场聚集了大量海鲜、玉子烧和早餐店，适合早起体验东京的市场烟火气。'), findsOneWidget);
    expect(find.text('4-16-2 Tsukiji, Chuo City'), findsOneWidget);

    await tester.tap(find.text('复制'));
    await tester.pump();
    expect(find.text('地址已复制'), findsOneWidget);
  });

  testWidgets('P5 加入行程后更新统计、持久化并可进入行程页', (tester) async {
    final pump = await _pump(tester, const SpotDetailPage(), 'zh', 1.0);

    await tester.tap(find.text('加入行程'));
    await tester.pumpAndSettle();

    expect(pump.trips.count, 1);
    expect(find.text('已加入'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(
      _storedPlaceIds(prefs.getStringList(TripModel.storageKey)),
      contains(SpotDetailPage.defaultSpotId),
    );

    final profilePump = await _pump(
      tester,
      const ProfilePage(),
      'zh',
      1.0,
      trips: pump.trips,
    );
    expect(profilePump.trips.count, 1);

    await tester.tap(find.text('我的行程'));
    await tester.pumpAndSettle();

    expect(find.byType(TripPage), findsOneWidget);
    expect(find.text('浅草寺'), findsOneWidget);
  });

  testWidgets('P14 行程可编辑备注、交通并导出文本', (tester) async {
    String? clipboardText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          clipboardText = call.arguments['text'] as String?;
        }
        return null;
      },
    );

    final trip = TripEntry(
      place: const SavedPlace(
        id: SpotDetailPage.defaultSpotId,
        titleKey: 'spot1',
        romaKey: 'p5_roma',
      ),
      date: DateTime(2026, 12, 23),
      hour: 9,
      minute: 30,
      note: '集合点：酒店前台',
      transportKey: 'trip_transport_subway',
    );
    final trips = TripModel(initialEntries: [trip]);
    await _pump(tester, const TripPage(), 'zh', 1.0, trips: trips);

    expect(find.text('浅草寺'), findsOneWidget);
    expect(find.text('09:30'), findsOneWidget);
    expect(find.text('集合点：酒店前台'), findsOneWidget);

    await tester.tap(find.byTooltip('编辑行程').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '改到 10 点集合');
    await tester.tap(
      find.descendant(of: find.byType(ChoiceChip), matching: find.text('打车')),
    );
    await tester.tap(find.widgetWithText(FilledButton, '保存'));
    await tester.pumpAndSettle();

    final saved = trips.entries.single;
    expect(saved.note, '改到 10 点集合');
    expect(saved.transportKey, 'trip_transport_taxi');
    expect(find.text('改到 10 点集合'), findsOneWidget);

    await tester.tap(find.byTooltip('复制行程'));
    await tester.pumpAndSettle();
    expect(clipboardText, contains('浅草寺'));
    expect(clipboardText, contains('09:30'));
    expect(clipboardText, contains('改到 10 点集合'));
    expect(clipboardText, contains('打车'));
  });

  testWidgets('P14 可通过日期标签跨日移动行程', (tester) async {
    final trips = TripModel(
      initialEntries: [
        TripEntry(
          place: const SavedPlace(id: 'move_spot', titleKey: 'spot1'),
          date: DateTime(2026, 12, 23),
        ),
      ],
    );
    await _pump(tester, const TripPage(), 'zh', 1.0, trips: trips);

    await tester.tap(find.byTooltip('移动到其他日期'));
    await tester.pumpAndSettle();
    expect(find.text('移动到其他日期'), findsOneWidget);

    await tester.tap(find.text('24'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确定').last);
    await tester.pumpAndSettle();

    expect(
      trips.entries.single.date,
      DateTime(2026, 12, 24),
    );
    expect(find.textContaining('已移动到'), findsOneWidget);
  });

  testWidgets('P14 JSON 备份可选择文件并合并导入', (tester) async {
    final trips = TripModel(
      initialEntries: [
        TripEntry(
          place: const SavedPlace(id: 'existing_spot', titleKey: 'spot1'),
          date: DateTime(2026, 12, 23),
        ),
      ],
    );
    const backupJson = '''
{
  "app": "Wander",
  "version": 1,
  "entries": [
    {
      "place": {"id": "imported_spot", "titleKey": "spot2"},
      "date": "2026-12-25T10:00:00.000",
      "note": "备份导入备注"
    }
  ]
}
''';
    await _pump(
      tester,
      TripPage(backupFiles: _FakeTripBackupFiles(backupJson)),
      'zh',
      1.0,
      trips: trips,
    );

    await tester.tap(find.byTooltip('备份与导入'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('导入 JSON 备份'));
    await tester.pumpAndSettle();

    expect(find.text('导入行程备份'), findsOneWidget);
    await tester.tap(find.text('合并导入'));
    await tester.pumpAndSettle();

    expect(trips.count, 2);
    expect(trips.ids, containsAll(['existing_spot', 'imported_spot']));
    expect(find.text('备份导入备注'), findsOneWidget);
    expect(find.textContaining('已导入 1 条行程'), findsOneWidget);
  });

  testWidgets('P14 导入损坏 JSON 时显示错误且不改变行程', (tester) async {
    final trips = TripModel(
      initialEntries: [
        TripEntry(
          place: const SavedPlace(id: 'existing_spot', titleKey: 'spot1'),
        ),
      ],
    );
    await _pump(
      tester,
      TripPage(backupFiles: _FakeTripBackupFiles('{not-valid-json')),
      'zh',
      1.0,
      trips: trips,
    );

    await tester.tap(find.byTooltip('备份与导入'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('导入 JSON 备份'));
    await tester.pumpAndSettle();

    expect(trips.count, 1);
    expect(
      find.text('无法识别该文件，请选择 Wander 导出的 JSON 备份。'),
      findsOneWidget,
    );
  });

  testWidgets('P14 可进入行程长图预览', (tester) async {
    final trips = TripModel(
      initialEntries: [
        TripEntry(
          place: const SavedPlace(id: 'image_spot', titleKey: 'spot1'),
          date: DateTime(2026, 12, 25),
          hour: 10,
          minute: 30,
          note: '集合点：酒店前台',
        ),
      ],
    );
    await _pump(tester, const TripPage(), 'zh', 1.0, trips: trips);

    await tester.tap(find.byTooltip('备份与导入'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('导出行程图片'));
    await tester.pumpAndSettle();

    expect(find.byType(TripImagePreviewPage), findsOneWidget);
    expect(find.text('行程长图'), findsOneWidget);
    expect(find.text('集合点：酒店前台'), findsOneWidget);
  });

  testWidgets('P14 长图分享调用捕获与系统分享', (tester) async {
    final imageService = _FakeTripImageShare();
    await _pump(
      tester,
      TripImagePreviewPage(
        entries: [
          TripEntry(
            place: const SavedPlace(id: 'image_share', titleKey: 'spot1'),
            date: DateTime(2026, 12, 25),
          ),
        ],
        lang: 'zh',
        imageService: imageService,
      ),
      'zh',
      1.0,
    );

    await tester.tap(find.byIcon(Icons.ios_share_outlined));
    await tester.pumpAndSettle();

    expect(imageService.captureCount, 1);
    expect(imageService.shareCount, 1);
    expect(imageService.sharedBytes, Uint8List.fromList([1, 2, 3]));
    expect(imageService.sharedFileName, startsWith('wander-trip-'));
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('P14 行程按日期分组并支持同日排序', (tester) async {
    final first = TripEntry(
      place: const SavedPlace(id: 'a', titleKey: 'spot1'),
      date: DateTime(2026, 12, 24),
      hour: 9,
      order: 0,
    );
    final second = TripEntry(
      place: const SavedPlace(id: 'b', titleKey: 'spot2'),
      date: DateTime(2026, 12, 24),
      hour: 11,
      order: 1,
    );
    final trips = TripModel(initialEntries: [first, second]);
    await _pump(tester, const TripPage(), 'zh', 1.0, trips: trips);

    expect(find.text('12月24日 周四'), findsOneWidget);
    await trips.reorderGroup(DateTime(2026, 12, 24), 0, 2);
    expect(trips.sortedEntries.map((e) => e.place.id), ['b', 'a']);
  });

  test('TripModel 兼容旧版纯地点 JSON 并保留行程字段', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(TripModel.storageKey, [
      jsonEncode({
        'id': SpotDetailPage.defaultSpotId,
        'titleKey': 'spot1',
        'romaKey': 'p5_roma',
      }),
      jsonEncode({
        'version': 2,
        'place': {'id': 'custom', 'titleKey': 'spot2'},
        'date': '2026-12-25T00:00:00.000',
        'hour': 14,
        'minute': 0,
        'note': '预约号 A123',
        'transportKey': 'trip_transport_bus',
        'order': 1,
      }),
    ]);

    final model = TripModel();
    await model.load();

    expect(model.count, 2);
    final oldEntry = model.entries.firstWhere(
      (entry) => entry.place.id == SpotDetailPage.defaultSpotId,
    );
    expect(oldEntry.date, isNull);
    expect(oldEntry.note, isEmpty);

    final custom = model.entries.firstWhere(
      (entry) => entry.place.id == 'custom',
    );
    expect(custom.date, DateTime(2026, 12, 25));
    expect(custom.hour, 14);
    expect(custom.minute, 0);
    expect(custom.note, '预约号 A123');
    expect(custom.transportKey, 'trip_transport_bus');
  });

  testWidgets('P14 行程 · 渲染快照（人工目检用）', (tester) async {
    final trips = TripModel(
      initialEntries: [
        TripEntry(
          place: const SavedPlace(
            id: SpotDetailPage.defaultSpotId,
            titleKey: 'spot1',
            romaKey: 'p5_roma',
          ),
          date: DateTime(2026, 12, 23),
          hour: 9,
          minute: 30,
          note: '集合点：酒店前台',
          transportKey: 'trip_transport_subway',
        ),
        TripEntry(
          place: const SavedPlace(
            id: 'trip_second',
            titleKey: 'spot2',
            romaKey: 'spot2_roma',
          ),
          date: DateTime(2026, 12, 23),
          hour: 14,
          note: '预留午餐和拍照时间',
        ),
      ],
    );
    await _pump(tester, const TripPage(), 'zh', 1.0, trips: trips);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/p14_trip.png'),
    );
  });

  testWidgets('P4 按行程顺序展示估算距离、用时并切换交通方式', (tester) async {
    final trips = TripModel(
      initialEntries: [
        TripEntry(
          place: const SavedPlace(
            id: 'spot_demo_tokyo_1',
            titleKey: 'spot1',
            romaKey: 'p5_roma',
          ),
          date: DateTime(2026, 12, 23),
        ),
        TripEntry(
          place: const SavedPlace(
            id: 'spot_demo_tokyo_2',
            titleKey: 'spot2',
            romaKey: 'spot2_roma',
          ),
          date: DateTime(2026, 12, 23),
        ),
      ],
    );

    await _pump(tester, const MapPage(), 'zh', 1.0, trips: trips);
    await tester.pumpAndSettle();

    expect(find.byType(MapPage), findsOneWidget);
    expect(find.textContaining('公里'), findsAtLeastNWidgets(1));
    expect(find.text('地铁'), findsOneWidget);

    await tester.tap(find.text('地铁'));
    await tester.pumpAndSettle();
    expect(find.textContaining('分钟'), findsAtLeastNWidgets(1));
  });

  testWidgets('P4 接收当前城市的初始点位', (tester) async {
    await _pump(
      tester,
      MapPage(
        arguments: MapArguments(
          initialStops: [
            MapStop(
              id: 'spot_kyoto_fushimi',
              titleKey: 'kyoto_fushimi',
              point: const GeoPoint(34.9671, 135.7727),
            ),
            MapStop(
              id: 'spot_kyoto_kinkaku',
              titleKey: 'kyoto_kinkaku',
              point: const GeoPoint(35.0394, 135.7292),
            ),
          ],
        ),
      ),
      'zh',
      1.0,
    );
    await tester.pumpAndSettle();

    expect(find.byType(MapPage), findsOneWidget);
    expect(find.textContaining('公里'), findsAtLeastNWidgets(1));
  });

  testWidgets('P14 可进入 P4 行程地图', (tester) async {
    final trips = TripModel(
      initialEntries: [
        TripEntry(
          place: const SavedPlace(id: 'spot_demo_tokyo_1', titleKey: 'spot1'),
          date: DateTime(2026, 12, 23),
        ),
        TripEntry(
          place: const SavedPlace(id: 'spot_demo_tokyo_2', titleKey: 'spot2'),
          date: DateTime(2026, 12, 23),
        ),
      ],
    );

    await _pump(tester, const TripPage(), 'zh', 1.0, trips: trips);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.route_outlined).first);
    await tester.pumpAndSettle();

    expect(find.byType(MapPage), findsOneWidget);
  });

  testWidgets('P5 导航按钮携带当前点位进入 P4', (tester) async {
    await _pump(tester, const SpotDetailPage(), 'zh', 1.0);
    await tester.pumpAndSettle();

    await tester.tap(find.text('导航过去'));
    await tester.pumpAndSettle();

    expect(find.byType(MapPage), findsOneWidget);
  });

  testWidgets('P11 收藏列表展示已保存地点', (tester) async {
    final favorites = FavoritesModel(
      initialIds: {SpotDetailPage.defaultSpotId},
    );
    await _pump(tester, const ProfilePage(), 'zh', 1.0, favorites: favorites);

    await tester.tap(find.text('我的收藏'));
    await tester.pumpAndSettle();

    expect(find.byType(FavoritesPage), findsOneWidget);
    expect(find.text('浅草寺'), findsOneWidget);
  });

  testWidgets('P11 可进入翻译收藏列表', (tester) async {
    final translations = TranslationFavoritesModel(
      initialEntries: [
        const TranslationEntry(
          id: 'en|你好',
          source: '你好',
          target: 'en',
          result: 'Hello',
          savedAt: '',
        ),
      ],
    );
    await _pump(
      tester,
      const ProfilePage(),
      'zh',
      1.0,
      translations: translations,
    );

    expect(find.text('翻译收藏'), findsOneWidget);
    await tester.tap(find.text('翻译收藏'));
    await tester.pumpAndSettle();

    expect(find.byType(TranslationFavoritesPage), findsOneWidget);
    expect(find.text('你好'), findsOneWidget);
    expect(find.text('Hello'), findsOneWidget);
  });

  testWidgets('P4 地图 · 渲染快照（人工目检用）', (tester) async {
    await _pump(tester, const MapPage(), 'zh', 1.0);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/p4_map.png'),
    );
  });

  testWidgets('P5 点位详情 · 渲染快照（人工目检用）', (tester) async {
    await _pump(tester, const SpotDetailPage(), 'zh', 1.0);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/p5_spot.png'),
    );
  });

  testWidgets('P6 短语 · 搜索、分类、收藏筛选与持久化', (tester) async {
    final pump = await _pump(tester, const PhraseCardPage(), 'zh', 1.0);

    expect(find.text('请给我这个'), findsOneWidget);
    expect(find.text('请结账'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '结账');
    await tester.pumpAndSettle();
    expect(find.text('请结账'), findsOneWidget);
    expect(find.text('请给我这个'), findsNothing);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.text('问路'));
    await tester.pumpAndSettle();
    expect(find.text('请问车站在哪里？'), findsOneWidget);
    expect(find.text('请给我这个'), findsNothing);

    final firstRow = find.byKey(const ValueKey('phrase-row-ph5'));
    await tester.tap(
      find.descendant(of: firstRow, matching: find.byIcon(Icons.star_border)),
    );
    await tester.pumpAndSettle();
    expect(pump.phrases.contains('ph5'), isTrue);

    await tester.tap(find.byKey(const ValueKey('phrase-favorite-filter')));
    await tester.pumpAndSettle();
    expect(find.text('请问车站在哪里？'), findsOneWidget);
    expect(find.text('从这里到东京站要多久？'), findsNothing);

    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getStringList(PhraseFavoritesModel.defaultStorageKey),
      contains('ph5'),
    );
  });

  testWidgets('P6 点击播放日语原文并可停止朗读', (tester) async {
    final tts = _FakePhraseTts();
    await _pump(
      tester,
      PhraseCardPage(ttsService: tts),
      'zh',
      1.0,
    );

    expect(find.byIcon(Icons.play_arrow), findsWidgets);
    await tester.tap(find.byIcon(Icons.play_arrow).first);
    await tester.pumpAndSettle();

    expect(tts.lastText, 'これをください');
    expect(tts.lastLanguage, PhraseTtsService.phraseLanguage);
    expect(tts.lastRate, 1.0);
    expect(find.byIcon(Icons.pause_circle_outline), findsOneWidget);

    await tester.tap(find.byIcon(Icons.pause_circle_outline));
    await tester.pumpAndSettle();
    expect(tts.stopCount, 1);
    expect(find.byIcon(Icons.play_arrow), findsWidgets);
  });

  testWidgets('P6 语音引擎失败时显示可理解的提示', (tester) async {
    await _pump(
      tester,
      PhraseCardPage(ttsService: _FakePhraseTts(fail: true)),
      'zh',
      1.0,
    );

    await tester.tap(find.byIcon(Icons.play_arrow).first);
    await tester.pumpAndSettle();

    expect(
      find.textContaining('朗读失败'),
      findsOneWidget,
    );
  });

  testWidgets('P6 缺少日语语音包时提示安装或启用语音', (tester) async {
    final tts = _FakePhraseTts(fail: true, unavailable: true);
    await _pump(
      tester,
      PhraseCardPage(ttsService: tts),
      'zh',
      1.0,
    );

    await tester.tap(find.byIcon(Icons.play_arrow).first);
    await tester.pumpAndSettle();

    expect(find.textContaining('日语语音'), findsOneWidget);
    expect(find.textContaining('朗读失败'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('phrase-open-tts-settings')),
    );
    await tester.pumpAndSettle();
    expect(tts.openSettingsCount, 1);
  });

  testWidgets('P6 短语卡 · 渲染快照（人工目检用）', (tester) async {
    await _pump(tester, const PhraseCardPage(), 'zh', 1.0);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/p6_phrase.png'),
    );
  });

  testWidgets('P7 工具中心 · 渲染快照（人工目检用）', (tester) async {
    await _pump(tester, const ToolsPage(), 'zh', 1.0);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/p7_tools.png'),
    );
  });

  testWidgets('P8 汇率 · 渲染快照（人工目检用）', (tester) async {
    await _pump(tester, const CurrencyPage(), 'zh', 1.0);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/p8_currency.png'),
    );
  });

  testWidgets('P9 时区 · 添加、删除与本地持久化', (tester) async {
    final pump = await _pump(tester, const TimezonePage(), 'zh', 1.0);
    expect(pump.timezones.count, 3);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '伦敦');
    await tester.tap(find.widgetWithText(FilledButton, '确定'));
    await tester.pumpAndSettle();

    expect(find.text('伦敦'), findsOneWidget);
    expect(pump.timezones.count, 4);
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getStringList(TimezoneCitiesModel.storageKey),
      contains(predicate<String>((json) => json.contains('伦敦'))),
    );

    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '移除'));
    await tester.pumpAndSettle();

    expect(find.text('伦敦'), findsNothing);
    expect(pump.timezones.count, 3);
  });

  testWidgets('P9 时区 · 渲染快照（人工目检用）', (tester) async {
    await _pump(tester, const TimezonePage(), 'zh', 1.0);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/p9_timezone.png'),
    );
  });

  testWidgets('P10 翻译 · 渲染快照（人工目检用）', (tester) async {
    await _pump(tester, const TranslatePage(), 'zh', 1.0);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/p10_translate.png'),
    );
  });

  testWidgets('P11 我的 · 城市与短语统计来自真实目录', (tester) async {
    await _pump(tester, const ProfilePage(), 'zh', 1.0);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('16'), findsOneWidget);
  });

  testWidgets('P11 我的 · 快捷切换浅色、深色和跟随系统', (tester) async {
    final pump = await _pump(tester, const ProfilePage(), 'zh', 1.0);

    await tester.tap(find.text('跟随系统'));
    await tester.pumpAndSettle();
    expect(pump.settings.themeMode, ThemeMode.system);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );

    await tester.tap(find.text('深色'));
    await tester.pumpAndSettle();
    expect(pump.settings.themeMode, ThemeMode.dark);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    final scaffoldContext = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(scaffoldContext).brightness, Brightness.dark);
  });

  testWidgets('P11 我的 · 渲染快照（人工目检用）', (tester) async {
    await _pump(tester, const ProfilePage(), 'zh', 1.0);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/p11_profile.png'),
    );
  });

  testWidgets('P12 设置与关于 · 渲染快照（人工目检用）', (tester) async {
    await _pump(tester, const SettingsPage(), 'zh', 1.0);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/p12_settings.png'),
    );
  });

  testWidgets('P12 语言切换：弹层选择后全局文案与本地存储更新', (tester) async {
    final pump = await _pump(tester, const SettingsPage(), 'zh', 1.0);

    expect(find.text('设置'), findsOneWidget);
    await tester.tap(find.text('中文').first);
    await tester.pumpAndSettle();

    expect(find.text('English'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(pump.settings.lang, 'en');
    expect(find.text('Settings'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AppSettingsModel.langStorageKey), 'en');
  });

  testWidgets('P12 主题切换：选择深色后模型与本地存储更新', (tester) async {
    final pump = await _pump(tester, const SettingsPage(), 'zh', 1.0);

    await tester.tap(find.text('浅色').first);
    await tester.pumpAndSettle();

    expect(find.text('深色'), findsOneWidget);
    await tester.tap(find.text('深色'));
    await tester.pumpAndSettle();

    expect(pump.settings.themeMode, ThemeMode.dark);
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getString(AppSettingsModel.themeStorageKey),
      ThemeMode.dark.name,
    );
  });

  testWidgets('P8 汇率接口成功后替换本地演示汇率', (tester) async {
    final client = MockClient((request) async {
      expect(request.url.host, 'open.er-api.com');
      return http.Response(
        jsonEncode({
          'result': 'success',
          'rates': {'JPY': 22.1},
        }),
        200,
      );
    });

    await _pump(tester, const CurrencyPage(), 'zh', 1.0, client: client);
    await tester.pumpAndSettle();

    expect(find.text('1 CNY = 22.10 JPY'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsNothing);
  });

  testWidgets('P8 汇率失败时显示重试并保留默认换算', (tester) async {
    final client = MockClient(
      (_) async => http.Response('service unavailable', 503),
    );

    await _pump(tester, const CurrencyPage(), 'zh', 1.0, client: client);
    await tester.pumpAndSettle();

    expect(find.text('1 CNY = 21.42 JPY'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
  });

  testWidgets('P10 输入后调用翻译接口并显示结果', (tester) async {
    final client = MockClient((request) async {
      expect(request.url.host, 'api.mymemory.translated.net');
      return http.Response(
        jsonEncode({
          'responseData': {'translatedText': 'Hello'},
        }),
        200,
      );
    });

    final pump = await _pump(
      tester,
      const TranslatePage(),
      'zh',
      1.0,
      client: client,
    );
    await tester.enterText(find.byType(TextField), '你好');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Hello'), findsOneWidget);

    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async => null,
    );
    final copyButton = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.copy_outlined),
        matching: find.byType(IconButton),
      ),
    );
    expect(copyButton.onPressed, isNotNull);
    await tester.tap(find.byIcon(Icons.copy_outlined));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('复制成功'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.star_border));
    await tester.pump(const Duration(milliseconds: 200));
    expect(pump.translations.count, 1);
    expect(find.text('已收藏翻译'), findsOneWidget);
    expect(pump.translations.count, 1);

    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(TranslationFavoritesModel.storageKey);
    expect(stored, hasLength(1));
    expect(stored!.single, contains('"result":"Hello"'));
  });

  testWidgets('P12 用户协议和隐私政策可进入并显示正文', (tester) async {
    await _pump(tester, const SettingsPage(), 'zh', 1.0);

    await tester.tap(find.text('用户协议'));
    await tester.pumpAndSettle();
    expect(find.byType(TermsPage), findsOneWidget);
    expect(find.textContaining('课程期末作业'), findsOneWidget);

    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('隐私政策'));
    await tester.pumpAndSettle();
    expect(find.byType(PrivacyPage), findsOneWidget);
    expect(find.textContaining('不需要注册账号'), findsOneWidget);
  });

  testWidgets('P2 天气接口成功后更新首页温度', (tester) async {
    final client = MockClient((request) async {
      expect(request.url.host, 'api.open-meteo.com');
      return http.Response(
        jsonEncode({
          'current': {'temperature_2m': 31.4, 'weather_code': 0},
        }),
        200,
      );
    });

    await _pump(tester, const HomePage(), 'zh', 1.0, client: client);
    await tester.pumpAndSettle();

    expect(find.text('31°C'), findsOneWidget);
  });

  testWidgets('P13 城市包可下载、显示进度结果并可重新下载', (tester) async {
    final indexBody = jsonEncode({
      'packs': [
        {
          'id': 'tokyo',
          'cityKey': 'city_name',
          'version': '1.0.0',
          'updatedAt': '2026-12-23T09:00:00+09:00',
          'sizeBytes': 18,
          'url': 'tokyo.json',
        },
      ],
    });
    final packBody = jsonEncode({'id': 'tokyo', 'version': '1.0.0'});
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/index.json')) {
        return http.Response(indexBody, 200);
      }
      return http.Response(packBody, 200);
    });
    final services = AppServices.test(
      client: client,
      packFiles: _InMemoryPackFiles(),
    );

    await _pump(
      tester,
      const OfflinePacksPage(),
      'zh',
      1.0,
      services: services,
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, '下载'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '下载'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(services.packs.state('tokyo').status, PackStatus.installed);
    expect(find.text('已安装'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, '重新下载'), findsOneWidget);
  });

  testWidgets('P3 已下载城市包后信息标签显示实际大小', (tester) async {
    final indexBody = jsonEncode({
      'packs': [
        {
          'id': 'tokyo',
          'cityKey': 'city_name',
          'version': '1.0.0',
          'updatedAt': '2026-12-23T09:00:00+09:00',
          'sizeBytes': 18,
          'url': 'tokyo.json',
        },
      ],
    });
    final packBody = jsonEncode({'id': 'tokyo', 'version': '1.0.0'});
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/index.json')) {
        return http.Response(indexBody, 200);
      }
      return http.Response(packBody, 200);
    });
    final services = AppServices.test(
      client: client,
      packFiles: _InMemoryPackFiles(),
    );
    await _pump(tester, const CityDetailPage(), 'zh', 1.0, services: services);

    await tester.runAsync(() async {
      await services.packs.loadManifest();
      await services.packs.download('tokyo');
    });
    await tester.pumpAndSettle();

    expect(find.text('0.0 KB'), findsOneWidget);
  });

  testWidgets('全局路由表可构建', (tester) async {
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const WanderApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

Set<String> _storedPlaceIds(List<String>? raw) {
  return (raw ?? const <String>{}).map((item) {
    try {
      final decoded = jsonDecode(item) as Map<String, dynamic>;
      if (decoded['place'] is Map) {
        return TripEntry.fromJson(decoded).place.id;
      }
      return SavedPlace.fromJson(decoded).id;
    } on Object {
      return item;
    }
  }).toSet();
}

typedef PumpResult = ({
  FavoritesModel favorites,
  TripModel trips,
  TranslationFavoritesModel translations,
  TimezoneCitiesModel timezones,
  PhraseFavoritesModel phrases,
  AppSettingsModel settings,
});

class _FakePhraseTts extends PhraseTtsService {
  _FakePhraseTts({this.fail = false, this.unavailable = false});

  final bool fail;
  final bool unavailable;
  String? lastText;
  String? lastLanguage;
  double? lastRate;
  int stopCount = 0;
  int openSettingsCount = 0;

  @override
  String? get failureKey => unavailable
      ? PhraseTtsService.unavailableFailureKey
      : null;

  @override
  Future<bool> openSystemSettings() async {
    openSettingsCount++;
    return true;
  }

  @override
  Future<bool> speak({
    required String text,
    String language = PhraseTtsService.phraseLanguage,
    double rate = 1,
    String? id,
  }) async {
    if (fail) return false;
    lastText = text;
    lastLanguage = language;
    lastRate = rate;
    speakingId.value = id;
    return true;
  }

  @override
  Future<void> stop() async {
    stopCount++;
    speakingId.value = null;
  }
}

class _FakeTripBackupFiles extends TripBackupFiles {
  const _FakeTripBackupFiles(this.content);

  final String content;

  @override
  Future<String?> pickJson() async => content;
}

class _FakeTripImageShare extends TripImageShareService {
  int captureCount = 0;
  int shareCount = 0;
  Uint8List? sharedBytes;
  String? sharedFileName;

  @override
  Future<Uint8List?> capture(
    GlobalKey boundaryKey, {
    double pixelRatio = 3,
  }) async {
    captureCount++;
    return Uint8List.fromList([1, 2, 3]);
  }

  @override
  Future<bool> sharePng(
    Uint8List bytes, {
    required String fileName,
  }) async {
    shareCount++;
    sharedBytes = bytes;
    sharedFileName = fileName;
    return true;
  }
}

class _InMemoryPackFiles implements PackFileBackend {
  final Map<String, List<int>> _files = {};

  @override
  Future<void> delete(String id) async => _files.remove(id);

  @override
  Future<List<int>?> read(String id) async => _files[id];

  @override
  Future<void> write(String id, List<int> bytes) async {
    _files[id] = List<int>.from(bytes);
  }
}

Future<PumpResult> _pump(
  WidgetTester tester,
  Widget page,
  String lang,
  double scale, {
  ThemeMode? themeMode,
  FavoritesModel? favorites,
  TripModel? trips,
  TranslationFavoritesModel? translations,
  TimezoneCitiesModel? timezones,
  PhraseFavoritesModel? phrases,
  http.Client? client,
  AppServices? services,
}) async {
  tester.view.physicalSize = const Size(1125, 2436);
  tester.view.devicePixelRatio = 3.0;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final favoriteModel = favorites ?? FavoritesModel();
  final tripModel = trips ?? TripModel();
  final translationModel = translations ?? TranslationFavoritesModel();
  final timezoneModel = timezones ?? TimezoneCitiesModel();
  await timezoneModel.load();
  final phraseModel = phrases ?? PhraseFavoritesModel();
  await phraseModel.load();
  final settingsModel = AppSettingsModel(
    lang: lang,
    themeMode: themeMode ?? ThemeMode.light,
  );
  final appServices =
      services ??
      AppServices.test(
        client: client ?? MockClient((_) async => http.Response('error', 500)),
      );
  await tester.pumpWidget(
    ServicesScope(
      services: appServices,
      child: TripScope(
        model: tripModel,
        child: TranslationFavoritesScope(
          model: translationModel,
          child: FavoritesScope(
            model: favoriteModel,
            child: TimezoneCitiesScope(
              model: timezoneModel,
              child: PhraseFavoritesScope(
                model: phraseModel,
                child: WScope(
                  model: settingsModel,
                  child: AnimatedBuilder(
                    animation: settingsModel,
                    builder: (context, _) => MaterialApp(
                      theme: WTheme.light(),
                      darkTheme: WTheme.dark(),
                      themeMode: settingsModel.themeMode,
                      locale: Locale(lang),
                      localizationsDelegates: const [
                        GlobalMaterialLocalizations.delegate,
                        GlobalWidgetsLocalizations.delegate,
                        GlobalCupertinoLocalizations.delegate,
                      ],
                      supportedLocales: const [
                        Locale('zh'),
                        Locale('en'),
                        Locale('ko'),
                      ],
                      home: page,
                      onGenerateRoute: wanderOnGenerateRoute,
                      routes: {
                        TripPage.route: (_) => const TripPage(),
                        MapPage.route: (_) => const MapPage(),
                        FavoritesPage.route: (_) => const FavoritesPage(),
                        TranslationFavoritesPage.route: (_) =>
                            const TranslationFavoritesPage(),
                        TermsPage.route: (_) => const TermsPage(),
                        PrivacyPage.route: (_) => const PrivacyPage(),
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (
    favorites: favoriteModel,
    trips: tripModel,
    translations: translationModel,
    timezones: timezoneModel,
    phrases: phraseModel,
    settings: settingsModel,
  );
}
