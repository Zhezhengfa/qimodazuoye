import 'dart:convert';

import 'saved_places.dart';
import 'trips.dart';

/// 行程 JSON 备份的解析结果。
class TripBackupParseResult {
  const TripBackupParseResult({
    required this.entries,
    required this.skipped,
  });

  final List<TripEntry> entries;
  final int skipped;
}

/// 备份文件格式无法解析，或文件中没有任何有效行程。
class TripBackupFormatException implements Exception {
  const TripBackupFormatException([this.message = 'invalid-trip-backup']);

  final String message;

  @override
  String toString() => message;
}

/// Wander 行程备份的 JSON 编解码。
///
/// 同时兼容：
/// - 当前带版本号的 `{app, version, entries}` 备份；
/// - 仅包含行程对象的数组；
/// - 旧版纯地点 ID 数组。
class TripBackupCodec {
  const TripBackupCodec();

  static const String appId = 'Wander';
  static const int version = 1;

  String encode(
    List<TripEntry> entries, {
    DateTime? exportedAt,
  }) {
    final payload = <String, Object?>{
      'app': appId,
      'type': 'trip-backup',
      'version': version,
      'exportedAt': (exportedAt ?? DateTime.now()).toIso8601String(),
      'entries': entries.map((entry) => entry.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  TripBackupParseResult decode(String raw) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(raw);
    } on Object {
      throw const TripBackupFormatException();
    }

    List<Object?> rawEntries;
    if (decoded is List) {
      rawEntries = decoded;
    } else if (decoded is Map) {
      if (decoded['app'] != null && decoded['app'] != appId) {
        throw const TripBackupFormatException();
      }
      final rawVersion = decoded['version'];
      if (rawVersion is num && rawVersion > version) {
        throw const TripBackupFormatException();
      }

      final candidates = decoded['entries'] ??
          decoded['trips'] ??
          decoded['items'] ??
          decoded['data'];
      if (candidates is! List) {
        throw const TripBackupFormatException();
      }
      rawEntries = candidates;
    } else {
      throw const TripBackupFormatException();
    }

    final entries = <TripEntry>[];
    var skipped = 0;

    for (final item in rawEntries) {
      try {
        final TripEntry entry;
        if (item is String) {
          final id = item.trim();
          if (id.isEmpty) {
            skipped++;
            continue;
          }
          entry = TripEntry.forPlace(SavedPlace.fallback(id));
        } else if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          entry = TripEntry.fromJson(map);
        } else {
          skipped++;
          continue;
        }

        if (entry.place.id.trim().isEmpty) {
          skipped++;
          continue;
        }
        entries.add(entry);
      } on Object {
        skipped++;
      }
    }

    if (entries.isEmpty) {
      throw const TripBackupFormatException();
    }

    return TripBackupParseResult(entries: entries, skipped: skipped);
  }
}
