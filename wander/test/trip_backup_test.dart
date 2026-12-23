import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wander/core/saved_places.dart';
import 'package:wander/core/trip_backup.dart';
import 'package:wander/core/trips.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('TripBackupCodec', () {
    test('完整行程可编码并保留日期、交通、备注和坐标', () {
      final entry = TripEntry(
        place: const SavedPlace(
          id: 'tokyo_spot_1',
          titleKey: 'spot1',
          localKey: 'p5_local',
          romaKey: 'p5_roma',
          latitude: 35.7148,
          longitude: 139.7967,
        ),
        date: DateTime(2026, 12, 24, 10, 30),
        hour: 10,
        minute: 30,
        note: '预约号 A123',
        transportKey: 'trip_transport_subway',
        order: 2,
      );

      final raw = const TripBackupCodec().encode([entry]);
      final decoded = jsonDecode(raw) as Map<String, dynamic>;

      expect(decoded['app'], 'Wander');
      expect(decoded['version'], 1);
      expect(decoded['entries'], hasLength(1));

      final result = const TripBackupCodec().decode(raw);
      expect(result.skipped, 0);
      final restored = result.entries.single;
      expect(restored.place.id, 'tokyo_spot_1');
      expect(restored.place.latitude, 35.7148);
      expect(restored.place.longitude, 139.7967);
      expect(restored.date, DateTime(2026, 12, 24, 10, 30));
      expect(restored.hour, 10);
      expect(restored.minute, 30);
      expect(restored.note, '预约号 A123');
      expect(restored.transportKey, 'trip_transport_subway');
      expect(restored.order, 2);
    });

    test('兼容旧版纯地点 ID 和行程数组', () {
      final result = const TripBackupCodec().decode(
        jsonEncode({
          'version': 1,
          'entries': [
            'legacy_spot',
            {
              'place': {
                'id': 'full_spot',
                'titleKey': 'spot2',
              },
              'note': '完整对象',
            },
            {'id': ''},
            42,
          ],
        }),
      );

      expect(result.entries.map((entry) => entry.place.id), [
        'legacy_spot',
        'full_spot',
      ]);
      expect(result.skipped, 2);
    });

    test('无法解析或没有有效条目时抛出格式异常', () {
      expect(
        () => const TripBackupCodec().decode('{not-json'),
        throwsA(isA<TripBackupFormatException>()),
      );
      expect(
        () => const TripBackupCodec().decode(jsonEncode({'entries': []})),
        throwsA(isA<TripBackupFormatException>()),
      );
      expect(
        () => const TripBackupCodec().decode(
          jsonEncode({
            'app': 'OtherApp',
            'entries': [
              {'id': 'x'},
            ],
          }),
        ),
        throwsA(isA<TripBackupFormatException>()),
      );
    });
  });

  group('TripModel importEntries', () {
    test('合并导入时新增、更新并保留未冲突条目', () async {
      final first = TripEntry(
        place: const SavedPlace(id: 'a', titleKey: 'spot1'),
        note: '旧备注',
      );
      final model = TripModel(initialEntries: [first]);

      final updated = first.copyWith(note: '新备注');
      final added = TripEntry(
        place: const SavedPlace(id: 'b', titleKey: 'spot2'),
      );

      final summary = await model.importEntries([updated, added]);

      expect(summary.imported, 2);
      expect(summary.added, 1);
      expect(summary.updated, 1);
      expect(model.count, 2);
      expect(model.entries.firstWhere((e) => e.place.id == 'a').note, '新备注');
    });

    test('覆盖导入会清空旧行程并标记为替换模式', () async {
      final old = TripEntry(
        place: const SavedPlace(id: 'old', titleKey: 'spot1'),
      );
      final incoming = TripEntry(
        place: const SavedPlace(id: 'new', titleKey: 'spot2'),
      );
      final model = TripModel(initialEntries: [old]);

      final summary = await model.importEntries(
        [incoming],
        replace: true,
      );

      expect(summary.replaced, isTrue);
      expect(summary.added, 1);
      expect(summary.updated, 0);
      expect(model.count, 1);
      expect(model.ids, {'new'});
    });
  });
}
