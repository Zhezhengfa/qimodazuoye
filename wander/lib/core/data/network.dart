import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'packs.dart';
import 'pack_file_backend.dart';
import 'route_repository.dart';

/// 统一的 HTTP 客户端：超时、非 2xx 状态与网络异常都转成 [ApiException]。
class ApiClient {
  ApiClient({http.Client? client, this.timeout = const Duration(seconds: 10)})
      : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  Future<String> getString(Uri uri, {Map<String, String>? headers}) async {
    try {
      final response = await _client
          .get(uri, headers: headers)
          .timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException('HTTP ${response.statusCode}');
      }
      return response.body;
    } on TimeoutException {
      throw const ApiException('request-timeout');
    } on http.ClientException catch (error) {
      throw ApiException(error.message);
    }
  }

  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _client.send(request).timeout(timeout);
  }

  void close() => _client.close();
}

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => 'ApiException($message)';
}

/// 带时间戳的本地缓存。网络失败时允许读取过期数据作为离线兜底。
class ResponseCache {
  ResponseCache({SharedPreferences? preferences})
      : _preferences = preferences;

  final SharedPreferences? _preferences;
  static const _prefix = 'wander.cache.';

  Future<SharedPreferences> _prefs() async =>
      _preferences ?? await SharedPreferences.getInstance();

  Future<Map<String, dynamic>?> _readEnvelope(String key) async {
    try {
      final prefs = await _prefs();
      final raw = prefs.getString('$_prefix$key');
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } on Object {
      return null;
    }
    return null;
  }

  /// 仅返回未过期缓存；过期或损坏时返回 null。
  Future<String?> readFresh(
    String key, {
    Duration maxAge = const Duration(minutes: 30),
  }) async {
    final envelope = await _readEnvelope(key);
    if (envelope == null) return null;

    final timestamp = DateTime.tryParse(
      envelope['updatedAt']?.toString() ?? '',
    );
    if (timestamp == null ||
        DateTime.now().difference(timestamp) > maxAge) {
      return null;
    }
    return envelope['data']?.toString();
  }

  /// 无论是否过期都读取，用于离线兜底。
  Future<String?> readStale(String key) async {
    final envelope = await _readEnvelope(key);
    return envelope?['data']?.toString();
  }

  Future<void> write(String key, String data) async {
    try {
      final prefs = await _prefs();
      await prefs.setString(
        '$_prefix$key',
        jsonEncode({
          'updatedAt': DateTime.now().toIso8601String(),
          'data': data,
        }),
      );
    } on Object {
      // 缓存失败不影响在线结果。
    }
  }
}

/// 汇率数据。
class CurrencyRate {
  const CurrencyRate({required this.rate, required this.updatedAt});

  final double rate;
  final DateTime updatedAt;
}

/// 天气数据（当前温度，单位摄氏度）。
class WeatherInfo {
  const WeatherInfo({
    required this.temperatureC,
    required this.weatherCode,
  });

  final double temperatureC;
  final int weatherCode;
}

/// 翻译结果。
class TranslationResult {
  const TranslationResult({
    required this.text,
    this.cached = false,
  });

  final String text;
  final bool cached;
}

class CurrencyRepository {
  CurrencyRepository(this.api, this.cache);

  final ApiClient api;
  final ResponseCache cache;
  static const _cacheKey = 'currency-cny-jpy';

  Future<CurrencyRate> latestCnyToJpy() async {
    try {
      final body = await api.getString(
        Uri.parse('https://open.er-api.com/v6/latest/CNY'),
      );
      final json = jsonDecode(body) as Map<String, dynamic>;
      if (json['result'] != 'success') {
        throw const ApiException('currency-service-error');
      }
      final rates = json['rates'] as Map<String, dynamic>;
      final rawRate = rates['JPY'];
      if (rawRate is! num) throw const ApiException('missing-jpy-rate');

      final rate = rawRate.toDouble();
      final updatedAt = DateTime.now();
      await cache.write(
        _cacheKey,
        jsonEncode({'rate': rate, 'updatedAt': updatedAt.toIso8601String()}),
      );
      return CurrencyRate(rate: rate, updatedAt: updatedAt);
    } on Object {
      final stale = await cache.readStale(_cacheKey);
      if (stale != null) {
        final data = jsonDecode(stale) as Map<String, dynamic>;
        final rate = (data['rate'] as num?)?.toDouble();
        if (rate != null) {
          return CurrencyRate(
            rate: rate,
            updatedAt:
                DateTime.tryParse(data['updatedAt']?.toString() ?? '') ??
                    DateTime.now(),
          );
        }
      }
      rethrow;
    }
  }
}

class WeatherRepository {
  WeatherRepository(this.api, this.cache);

  final ApiClient api;
  final ResponseCache cache;
  static const _cacheKey = 'weather-tokyo';

  Future<WeatherInfo> currentTokyo() async {
    try {
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=35.6762&longitude=139.6503'
        '&current=temperature_2m,weather_code&timezone=Asia%2FTokyo',
      );
      final body = await api.getString(uri);
      final json = jsonDecode(body) as Map<String, dynamic>;
      final current = json['current'] as Map<String, dynamic>;
      final temperature = current['temperature_2m'];
      final code = current['weather_code'];
      if (temperature is! num || code is! num) {
        throw const ApiException('invalid-weather-payload');
      }

      final info = WeatherInfo(
        temperatureC: temperature.toDouble(),
        weatherCode: code.toInt(),
      );
      await cache.write(_cacheKey, jsonEncode({
        'temperatureC': info.temperatureC,
        'weatherCode': info.weatherCode,
        'updatedAt': DateTime.now().toIso8601String(),
      }));
      return info;
    } on Object {
      final stale = await cache.readStale(_cacheKey);
      if (stale != null) {
        final data = jsonDecode(stale) as Map<String, dynamic>;
        final temp = (data['temperatureC'] as num?)?.toDouble();
        final code = (data['weatherCode'] as num?)?.toInt();
        if (temp != null && code != null) {
          return WeatherInfo(temperatureC: temp, weatherCode: code);
        }
      }
      rethrow;
    }
  }
}

class TranslateRepository {
  TranslateRepository(this.api, this.cache);

  final ApiClient api;
  final ResponseCache cache;

  static const _languageMap = {
    'zh': 'zh-CN',
    'en': 'en',
    'ko': 'ko-KR',
  };

  Future<TranslationResult> translate({
    required String text,
    required String targetLang,
  }) async {
    final query = text.trim();
    if (query.isEmpty) {
      return const TranslationResult(text: '');
    }

    final target = _languageMap[targetLang] ?? 'en';
    final cacheKey = 'translate:$target:$query';
    final fresh = await cache.readFresh(
      cacheKey,
      maxAge: const Duration(days: 1),
    );
    if (fresh != null) {
      return TranslationResult(text: fresh, cached: true);
    }

    try {
      final uri = Uri.parse(
        'https://api.mymemory.translated.net/get'
        '?q=${Uri.encodeQueryComponent(query)}'
        '&langpair=autodetect|$target',
      );
      final body = await api.getString(uri);
      final json = jsonDecode(body) as Map<String, dynamic>;
      final responseData =
          json['responseData'] as Map<String, dynamic>?;
      final translated = responseData?['translatedText']?.toString();
      if (translated == null || translated.isEmpty) {
        throw const ApiException('empty-translation');
      }

      await cache.write(cacheKey, translated);
      return TranslationResult(text: translated);
    } on Object {
      final stale = await cache.readStale(cacheKey);
      if (stale != null && stale.isNotEmpty) {
        return TranslationResult(text: stale, cached: true);
      }
      rethrow;
    }
  }
}

/// 页面访问的一组远程仓库。
class AppServices {
  AppServices({
    required this.api,
    required this.cache,
    PackController? packs,
    RouteRepository? routes,
  })  : currency = CurrencyRepository(api, cache),
        weather = WeatherRepository(api, cache),
        translation = TranslateRepository(api, cache),
        routes = routes ?? RouteRepository(api, cache),
        packs = packs ??
            PackController(PackRepository(api, cache));

  factory AppServices.test({
    http.Client? client,
    PackFileBackend? packFiles,
  }) {
    final api = ApiClient(client: client);
    final cache = ResponseCache();
    return AppServices(
      api: api,
      cache: cache,
      packs: PackController(
        PackRepository(api, cache, files: packFiles),
      ),
    );
  }

  static Future<AppServices> create() async {
    final preferences = await SharedPreferences.getInstance();
    final api = ApiClient();
    final cache = ResponseCache(preferences: preferences);
    return AppServices(api: api, cache: cache);
  }

  final ApiClient api;
  final ResponseCache cache;
  final CurrencyRepository currency;
  final WeatherRepository weather;
  final TranslateRepository translation;
  final RouteRepository routes;
  final PackController packs;

  void dispose() {
    api.close();
    packs.dispose();
  }
}

class ServicesScope extends InheritedWidget {
  const ServicesScope({
    super.key,
    required this.services,
    required super.child,
  });

  final AppServices services;

  static AppServices of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<ServicesScope>();
    assert(scope != null, 'ServicesScope 未挂载，检查 WanderApp');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(covariant ServicesScope oldWidget) =>
      services != oldWidget.services;
}
