import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wander/core/data/network.dart';
import 'package:wander/core/data/route_repository.dart';
import 'package:wander/core/geo.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('Haversine 计算东京站到浅草寺的近似距离', () {
    final distance = haversineMeters(
      GeoCatalog.tokyoStation,
      GeoCatalog.forId('tokyo_spot_1')!,
    );

    expect(distance, inExclusiveRange(4500, 6500));
  });

  test('网络路线失败时按交通速度生成估算路段', () async {
    final api = ApiClient(
      client: MockClient((_) async => http.Response('error', 500)),
    );
    final repository = RouteRepository(api, ResponseCache());

    final plan = await repository.plan(const [
      GeoPoint(35.6812, 139.7671),
      GeoPoint(35.7148, 139.7967),
    ], modeKey: RouteMode.walkKey);

    expect(plan.online, isFalse);
    expect(plan.degraded, isTrue);
    expect(plan.legs, hasLength(1));
    expect(plan.totalDistanceMeters, greaterThan(4000));
    expect(plan.totalDurationSeconds, greaterThan(3000));
  });

  test('OSRM 成功响应被解析、缓存并返回路网几何', () async {
    var requests = 0;
    final client = MockClient((request) async {
      requests++;
      return http.Response(
        jsonEncode({
          'code': 'Ok',
          'routes': [
            {
              'distance': 5200.0,
              'duration': 3900.0,
              'geometry': {
                'coordinates': [
                  [139.7671, 35.6812],
                  [139.7967, 35.7148],
                ],
              },
              'legs': [
                {'distance': 5200.0, 'duration': 3900.0},
              ],
            },
          ],
        }),
        200,
      );
    });
    final api = ApiClient(client: client);
    final cache = ResponseCache();
    final repository = RouteRepository(api, cache);
    final points = const [
      GeoPoint(35.6812, 139.7671),
      GeoPoint(35.7148, 139.7967),
    ];

    final first = await repository.plan(
      points,
      modeKey: RouteMode.walkKey,
      forceNetwork: true,
    );
    expect(first.source, 'osrm');
    expect(first.online, isTrue);
    expect(first.totalDistanceMeters, 5200);
    expect(first.geometry, hasLength(2));

    final second = await repository.plan(points, modeKey: RouteMode.walkKey);
    expect(second.source, 'osrm_cache');
    expect(second.cached, isTrue);
    expect(requests, 1);
  });

  test('少于两个坐标时抛出可展示的路线错误', () async {
    final repository = RouteRepository(
      ApiClient(client: MockClient((_) async => http.Response('', 500))),
      ResponseCache(),
    );

    expect(
      () => repository.plan(const [GeoPoint(35.6812, 139.7671)]),
      throwsA(isA<RouteException>()),
    );
  });
}
