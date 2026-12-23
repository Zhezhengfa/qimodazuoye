import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'network.dart';
import 'pack_file_backend.dart';

/// 城市包清单中的一个包。
class CityPackManifest {
  const CityPackManifest({
    required this.id,
    required this.cityKey,
    required this.version,
    required this.updatedAt,
    required this.url,
    required this.sizeBytes,
  });

  factory CityPackManifest.fromJson(
    Map<String, dynamic> json, {
    required String baseUrl,
  }) {
    final rawUrl = json['url']?.toString() ?? '';
    final url = rawUrl.startsWith('http')
        ? rawUrl
        : '$baseUrl${rawUrl.startsWith('/') ? rawUrl.substring(1) : rawUrl}';
    return CityPackManifest(
      id: json['id']?.toString() ?? '',
      cityKey: json['cityKey']?.toString() ?? 'city_name',
      version: json['version']?.toString() ?? '0.0.0',
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
      url: url,
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String cityKey;
  final String version;
  final DateTime updatedAt;
  final String url;
  final int sizeBytes;
}

class CityPackSpot {
  const CityPackSpot({
    required this.id,
    required this.nameKey,
    required this.localKey,
    required this.romaKey,
    required this.hoursKey,
    required this.categoryKey,
    required this.tagKey,
    required this.addressKey,
    required this.descriptionKeys,
    this.latitude,
    this.longitude,
    this.imageUrl,
    this.imageAsset,
    this.filterKey,
  });

  factory CityPackSpot.fromJson(Map<String, dynamic> json) {
    final descriptions = (json['descriptionKeys'] as List<dynamic>? ?? const [])
        .map((item) => item.toString())
        .where((key) => key.isNotEmpty)
        .toList();
    return CityPackSpot(
      id: json['id']?.toString() ?? '',
      nameKey: json['nameKey']?.toString() ?? 'spot1',
      localKey: json['localKey']?.toString() ?? 'p5_local',
      romaKey: json['romaKey']?.toString() ?? 'p5_roma',
      hoursKey: json['hoursKey']?.toString() ?? 'spot1_hours',
      categoryKey: json['categoryKey']?.toString() ?? 'spot1_cat',
      tagKey: json['tagKey']?.toString() ?? 'tag_must',
      addressKey: json['addressKey']?.toString() ?? 'p5_addr',
      descriptionKeys: descriptions.isEmpty
          ? const ['p5_desc1', 'p5_desc2', 'p5_desc3']
          : descriptions,
      latitude: (json['lat'] ?? json['latitude']) as num?,
      longitude: (json['lng'] ?? json['longitude']) as num?,
      imageUrl: json['imageUrl']?.toString(),
      imageAsset: json['imageAsset']?.toString(),
      filterKey: json['filterKey']?.toString(),
    );
  }

  final String id;
  final String nameKey;
  final String localKey;
  final String romaKey;
  final String hoursKey;
  final String categoryKey;
  final String tagKey;
  final String addressKey;
  final List<String> descriptionKeys;
  final num? latitude;
  final num? longitude;
  final String? imageUrl;
  final String? imageAsset;
  final String? filterKey;
}

class CityPackContent {
  const CityPackContent({
    required this.id,
    required this.version,
    required this.spots,
  });

  factory CityPackContent.fromJson(Map<String, dynamic> json) {
    final spots = (json['spots'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(CityPackSpot.fromJson)
        .where((spot) => spot.id.isNotEmpty)
        .toList();
    return CityPackContent(
      id: json['id']?.toString() ?? '',
      version: json['version']?.toString() ?? '0.0.0',
      spots: spots,
    );
  }

  final String id;
  final String version;
  final List<CityPackSpot> spots;
}

/// 已下载城市包的元数据。
class CityPackMetadata {
  const CityPackMetadata({
    required this.id,
    required this.version,
    required this.updatedAt,
    required this.downloadedAt,
    required this.sizeBytes,
    required this.storage,
    this.filePath,
  });

  factory CityPackMetadata.fromJson(Map<String, dynamic> json) {
    return CityPackMetadata(
      id: json['id']?.toString() ?? '',
      version: json['version']?.toString() ?? '0.0.0',
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
      downloadedAt:
          DateTime.tryParse(json['downloadedAt']?.toString() ?? '') ??
              DateTime.now(),
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      storage: json['storage']?.toString() ?? 'file',
      filePath: json['filePath']?.toString(),
    );
  }

  final String id;
  final String version;
  final DateTime updatedAt;
  final DateTime downloadedAt;
  final int sizeBytes;
  final String storage;
  final String? filePath;

  Map<String, dynamic> toJson() => {
        'id': id,
        'version': version,
        'updatedAt': updatedAt.toIso8601String(),
        'downloadedAt': downloadedAt.toIso8601String(),
        'sizeBytes': sizeBytes,
        'storage': storage,
        if (filePath != null) 'filePath': filePath,
      };
}

class PackStorage {
  PackStorage({
    SharedPreferences? preferences,
    PackFileBackend? files,
  })  : _preferences = preferences,
        _files = files ?? PackFileBackend();

  final SharedPreferences? _preferences;
  final PackFileBackend _files;
  static const _metadataKey = 'wander.packs.installed.v1';
  static String _dataKey(String id) => 'wander.pack.data.v1.$id';

  Future<SharedPreferences> _prefs() async =>
      _preferences ?? await SharedPreferences.getInstance();

  Future<Map<String, CityPackMetadata>> metadataMap() async {
    try {
      final prefs = await _prefs();
      final raw = prefs.getString(_metadataKey);
      if (raw == null || raw.isEmpty) return {};
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return {};
      return decoded.map(
        (key, value) => MapEntry(
          key,
          CityPackMetadata.fromJson(Map<String, dynamic>.from(value as Map)),
        ),
      );
    } on Object {
      return {};
    }
  }

  Future<void> saveMetadata(CityPackMetadata metadata) async {
    final all = await metadataMap();
    all[metadata.id] = metadata;
    final prefs = await _prefs();
    await prefs.setString(
      _metadataKey,
      jsonEncode(all.map((key, value) => MapEntry(key, value.toJson()))),
    );
  }

  Future<void> removeMetadata(String id) async {
    final all = await metadataMap();
    all.remove(id);
    final prefs = await _prefs();
    await prefs.setString(
      _metadataKey,
      jsonEncode(all.map((key, value) => MapEntry(key, value.toJson()))),
    );
    await prefs.remove(_dataKey(id));
  }

  Future<void> saveBytes(String id, List<int> bytes) async {
    if (kIsWeb) {
      final prefs = await _prefs();
      await prefs.setString(_dataKey(id), utf8.decode(bytes));
    } else {
      await _files.write(id, bytes);
    }
  }

  Future<List<int>?> readBytes(String id) async {
    if (kIsWeb) {
      final prefs = await _prefs();
      final raw = prefs.getString(_dataKey(id));
      return raw == null ? null : utf8.encode(raw);
    }
    return _files.read(id);
  }

  Future<void> deleteBytes(String id) async {
    if (kIsWeb) {
      final prefs = await _prefs();
      await prefs.remove(_dataKey(id));
    } else {
      await _files.delete(id);
    }
  }
}

class PackRepository {
  PackRepository(
    this.api,
    this.cache, {
    String baseUrl =
        'https://cdn.jsdelivr.net/gh/Zhezhengfa/qimodazuoye@main/packs/',
    SharedPreferences? preferences,
    PackFileBackend? files,
  })  : _baseUrl = baseUrl,
        _storage = PackStorage(preferences: preferences, files: files);

  final ApiClient api;
  final ResponseCache cache;
  final String _baseUrl;
  final PackStorage _storage;
  static const _manifestCacheKey = 'city-pack-manifest-v1';

  Future<List<CityPackManifest>> fetchManifest() async {
    try {
      final body = await api.getString(Uri.parse('${_baseUrl}index.json'));
      await cache.write(_manifestCacheKey, body);
      return _parseManifest(body);
    } on Object {
      final stale = await cache.readStale(_manifestCacheKey);
      if (stale != null) return _parseManifest(stale);
      rethrow;
    }
  }

  List<CityPackManifest> _parseManifest(String body) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final packs = json['packs'];
    if (packs is! List) throw const ApiException('invalid-pack-manifest');
    return packs
        .whereType<Map<String, dynamic>>()
        .map((item) => CityPackManifest.fromJson(item, baseUrl: _baseUrl))
        .where((item) => item.id.isNotEmpty && item.url.isNotEmpty)
        .toList();
  }

  Future<CityPackMetadata> download(
    CityPackManifest manifest, {
    void Function(int received, int? total)? onProgress,
  }) async {
    final request = http.Request('GET', Uri.parse(manifest.url));
    final response = await api.send(request);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException('HTTP ${response.statusCode}');
    }

    final bytes = <int>[];
    var received = 0;
    await for (final chunk in response.stream) {
      bytes.addAll(chunk);
      received += chunk.length;
      onProgress?.call(received, response.contentLength);
    }

    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is! Map<String, dynamic> ||
        decoded['id']?.toString() != manifest.id) {
      throw const ApiException('invalid-city-pack');
    }

    await _storage.saveBytes(manifest.id, bytes);
    final metadata = CityPackMetadata(
      id: manifest.id,
      version: manifest.version,
      updatedAt: manifest.updatedAt,
      downloadedAt: DateTime.now(),
      sizeBytes: bytes.length,
      storage: kIsWeb ? 'cache' : 'file',
    );
    await _storage.saveMetadata(metadata);
    return metadata;
  }

  Future<CityPackMetadata?> metadata(String id) async {
    final all = await _storage.metadataMap();
    return all[id];
  }

  Future<CityPackContent?> readContent(String id) async {
    final bytes = await _storage.readBytes(id);
    if (bytes == null || bytes.isEmpty) return null;
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map<String, dynamic>) return null;
      final content = CityPackContent.fromJson(decoded);
      return content.id == id ? content : null;
    } on Object {
      return null;
    }
  }

  Future<List<CityPackMetadata>> installed() => _storage.metadataMap().then(
        (map) => map.values.toList(),
      );

  Future<void> remove(String id) async {
    await _storage.deleteBytes(id);
    await _storage.removeMetadata(id);
  }
}

enum PackStatus { idle, downloading, installed, failed }

class PackState {
  const PackState({
    this.status = PackStatus.idle,
    this.progress,
    this.metadata,
    this.error,
  });

  final PackStatus status;
  final double? progress;
  final CityPackMetadata? metadata;
  final String? error;

  PackState copyWith({
    PackStatus? status,
    double? progress,
    CityPackMetadata? metadata,
    String? error,
    bool clearError = false,
    bool clearProgress = false,
  }) {
    return PackState(
      status: status ?? this.status,
      progress: clearProgress ? null : (progress ?? this.progress),
      metadata: metadata ?? this.metadata,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class PackController extends ChangeNotifier {
  PackController(this.repository) {
    unawaited(refresh());
  }

  final PackRepository repository;
  final Map<String, PackState> _states = {};
  final Map<String, CityPackContent> _contents = {};
  List<CityPackManifest> manifests = const [];
  bool loadingManifest = false;
  String? manifestError;

  PackState state(String id) =>
      _states[id] ?? const PackState();

  Future<void> refresh() async {
    final installed = await repository.installed();
    for (final metadata in installed) {
      _states[metadata.id] = PackState(
        status: PackStatus.installed,
        metadata: metadata,
      );
    }
    notifyListeners();
  }

  Future<CityPackContent?> loadContent(String id) async {
    final cached = _contents[id];
    if (cached != null) return cached;

    final metadata = await repository.metadata(id);
    if (metadata == null) return null;

    final content = await repository.readContent(id);
    if (content != null) _contents[id] = content;
    return content;
  }

  Future<void> loadManifest({bool force = false}) async {
    if (loadingManifest && !force) return;
    loadingManifest = true;
    manifestError = null;
    notifyListeners();

    try {
      manifests = await repository.fetchManifest();
    } on Object {
      manifestError = 'error';
    } finally {
      loadingManifest = false;
      notifyListeners();
    }
  }

  Future<void> download(String id) async {
    final manifest = manifests.where((item) => item.id == id).firstOrNull;
    if (manifest == null) {
      await loadManifest(force: true);
      final retry = manifests.where((item) => item.id == id).firstOrNull;
      if (retry == null) {
        _set(id, PackState(
          status: PackStatus.failed,
          metadata: state(id).metadata,
          error: 'error',
        ));
        return;
      }
      return _downloadManifest(retry);
    }
    await _downloadManifest(manifest);
  }

  Future<void> _downloadManifest(CityPackManifest manifest) async {
    _set(manifest.id, state(manifest.id).copyWith(
      status: PackStatus.downloading,
      progress: 0,
      clearError: true,
      clearProgress: true,
    ));

    try {
      final metadata = await repository.download(
        manifest,
        onProgress: (received, total) {
          final current = state(manifest.id);
          _set(
            manifest.id,
            current.copyWith(
              status: PackStatus.downloading,
              progress: total == null || total <= 0
                  ? null
                  : received / total,
            ),
          );
        },
      );
      _set(
        manifest.id,
        state(manifest.id).copyWith(
          status: PackStatus.installed,
          metadata: metadata,
          clearError: true,
          clearProgress: true,
        ),
      );
    } on Object {
      _set(manifest.id, state(manifest.id).copyWith(
        status: PackStatus.failed,
        error: 'error',
        clearProgress: true,
      ));
    }
  }

  Future<void> remove(String id) async {
    _contents.remove(id);
    await repository.remove(id);
    _set(id, const PackState());
  }

  void _set(String id, PackState value) {
    _states[id] = value;
    notifyListeners();
  }
}
