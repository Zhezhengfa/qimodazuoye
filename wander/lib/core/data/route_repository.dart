import 'dart:convert';

import '../geo.dart';
import 'network.dart';

/// 路线规划仓库：优先使用 OSRM 路网，失败时使用直线距离与交通速度估算。
class RouteRepository {
  RouteRepository(this.api, this.cache);

  final ApiClient api;
  final ResponseCache cache;

  Future<RoutePlan> plan(
    List<GeoPoint> points, {
    String modeKey = RouteMode.walkKey,
    bool forceNetwork = false,
  }) async {
    if (points.length < 2) {
      throw const RouteException('at-least-two-points');
    }

    final mode = RouteMode.forKey(modeKey);
    final cacheKey = _cacheKey(points, mode.key);

    if (mode.osrmProfile != null && !forceNetwork) {
      final fresh = await cache.readFresh(
        cacheKey,
        maxAge: const Duration(hours: 12),
      );
      if (fresh != null) {
        return _parseOsrm(fresh, points, mode, cached: true);
      }
    }

    if (mode.osrmProfile != null) {
      final uri = _osrmUri(points, mode.osrmProfile!);
      try {
        final body = await api.getString(uri);
        await cache.write(cacheKey, body);
        return _parseOsrm(body, points, mode, cached: false);
      } on Object {
        final stale = await cache.readStale(cacheKey);
        if (stale != null) {
          try {
            return _parseOsrm(stale, points, mode, cached: true);
          } on Object {
            // 缓存损坏时继续使用离线估算。
          }
        }
      }
    }

    return _estimate(points, mode);
  }

  RoutePlan _estimate(List<GeoPoint> points, RouteMode mode) {
    final legs = <RouteLeg>[];
    for (var i = 0; i < points.length - 1; i++) {
      final distance =
          haversineMeters(points[i], points[i + 1]) * mode.detourFactor;
      legs.add(
        RouteLeg(
          distanceMeters: distance,
          durationSeconds: distance / 1000 / mode.speedKmh * 3600,
          geometry: [points[i], points[i + 1]],
        ),
      );
    }
    return RoutePlan(
      points: points,
      legs: legs,
      online: false,
      degraded: true,
      source: 'estimate',
    );
  }

  RoutePlan _parseOsrm(
    String body,
    List<GeoPoint> points,
    RouteMode mode, {
    required bool cached,
  }) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic> || decoded['code'] != 'Ok') {
      throw const RouteException('osrm-invalid-response');
    }
    final routes = decoded['routes'];
    if (routes is! List || routes.isEmpty) {
      throw const RouteException('osrm-no-route');
    }
    final route = routes.first as Map<String, dynamic>;
    final rawLegs = route['legs'];

    final geometry = _parseGeometry(route['geometry']);
    final legs = <RouteLeg>[];
    if (rawLegs is List && rawLegs.isNotEmpty) {
      for (final item in rawLegs) {
        if (item is! Map<String, dynamic>) continue;
        final distance = (item['distance'] as num?)?.toDouble();
        final duration = (item['duration'] as num?)?.toDouble();
        if (distance == null || duration == null) continue;
        legs.add(RouteLeg(distanceMeters: distance, durationSeconds: duration));
      }
    }

    if (legs.isEmpty) {
      final distance = (route['distance'] as num?)?.toDouble();
      final duration = (route['duration'] as num?)?.toDouble();
      if (distance == null || duration == null) {
        throw const RouteException('osrm-missing-distance');
      }
      legs.add(
        RouteLeg(
          distanceMeters: distance,
          durationSeconds: duration,
          geometry: geometry,
        ),
      );
    }

    return RoutePlan(
      points: points,
      legs: legs,
      geometry: geometry,
      online: !cached,
      cached: cached,
      degraded: cached,
      source: cached ? 'osrm_cache' : 'osrm',
    );
  }

  List<GeoPoint> _parseGeometry(Object? raw) {
    if (raw is! Map<String, dynamic> || raw['coordinates'] is! List) {
      return const [];
    }
    final result = <GeoPoint>[];
    for (final coordinate in raw['coordinates'] as List) {
      if (coordinate is! List || coordinate.length < 2) continue;
      final lon = (coordinate[0] as num?)?.toDouble();
      final lat = (coordinate[1] as num?)?.toDouble();
      if (lat == null || lon == null) continue;
      result.add(GeoPoint(lat, lon));
    }
    return result;
  }

  Uri _osrmUri(List<GeoPoint> points, String profile) {
    final coordinates = points
        .map(
          (point) =>
              '${point.longitude.toStringAsFixed(6)},${point.latitude.toStringAsFixed(6)}',
        )
        .join(';');
    return Uri.parse(
      'https://router.project-osrm.org/route/v1/$profile/$coordinates'
      '?overview=full&geometries=geojson',
    );
  }

  String _cacheKey(List<GeoPoint> points, String modeKey) {
    final coordinates = points
        .map(
          (point) =>
              '${point.latitude.toStringAsFixed(5)},${point.longitude.toStringAsFixed(5)}',
        )
        .join('|');
    return 'osrm-$modeKey-$coordinates';
  }
}
