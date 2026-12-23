import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'saved_places.dart';

/// 行程中的一个地点及其规划信息。
///
/// [date] 只保留日期部分；[hour]/[minute] 为空表示暂未安排具体时间。
/// 标题、副标题和备注中的文案均使用 i18n 键或用户输入原文。
class TripEntry {
  const TripEntry({
    required this.place,
    this.date,
    this.hour,
    this.minute,
    this.note = '',
    this.transportKey = 'trip_transport_walk',
    this.order = 0,
  });

  factory TripEntry.forPlace(
    SavedPlace place, {
    DateTime? date,
    int? hour,
    int? minute,
  }) {
    final now = DateTime.now();
    return TripEntry(
      place: place,
      date: date ?? DateTime(now.year, now.month, now.day),
      hour: hour,
      minute: minute,
    );
  }

  factory TripEntry.fromJson(Map<String, dynamic> json) {
    final placeJson = json['place'] is Map
        ? Map<String, dynamic>.from(json['place'] as Map)
        : json;
    final rawDate = json['date']?.toString();
    return TripEntry(
      place: SavedPlace.fromJson(placeJson),
      date: rawDate == null || rawDate.isEmpty
          ? null
          : DateTime.tryParse(rawDate),
      hour: _int(json['hour']),
      minute: _int(json['minute']),
      note: json['note']?.toString() ?? '',
      transportKey: json['transportKey']?.toString() ?? 'trip_transport_walk',
      order: _int(json['order']) ?? 0,
    );
  }

  static int? _int(Object? value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '');
  }

  final SavedPlace place;
  final DateTime? date;
  final int? hour;
  final int? minute;
  final String note;
  final String transportKey;
  final int order;

  String? get dateKey {
    final value = date;
    if (value == null) return null;
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }

  bool get hasTime => hour != null && minute != null;

  TripEntry copyWith({
    SavedPlace? place,
    DateTime? date,
    int? hour,
    int? minute,
    String? note,
    String? transportKey,
    int? order,
    bool clearDate = false,
    bool clearTime = false,
  }) {
    return TripEntry(
      place: place ?? this.place,
      date: clearDate ? null : (date ?? this.date),
      hour: clearTime ? null : (hour ?? this.hour),
      minute: clearTime ? null : (minute ?? this.minute),
      note: note ?? this.note,
      transportKey: transportKey ?? this.transportKey,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toJson() => {
    'version': 2,
    'place': place.toJson(),
    if (date != null) 'date': date!.toIso8601String(),
    if (hour != null) 'hour': hour,
    if (minute != null) 'minute': minute,
    'note': note,
    'transportKey': transportKey,
    'order': order,
  };
}

/// 导入行程后的新增、更新和跳过数量。
class TripImportSummary {
  const TripImportSummary({
    required this.imported,
    required this.added,
    required this.updated,
    required this.skipped,
    required this.replaced,
  });

  final int imported;
  final int added;
  final int updated;
  final int skipped;
  final bool replaced;
}

/// 行程模型：在旧版“地点 ID 集合”上扩展日期、时间、备注、交通和排序。
class TripModel extends ChangeNotifier implements SavedPlaceSource {
  TripModel({Set<String>? initialIds, List<TripEntry>? initialEntries}) {
    if (initialEntries != null) {
      for (final entry in initialEntries) {
        _entries[entry.place.id] = entry;
      }
    } else {
      for (final id in initialIds ?? const <String>{}) {
        _entries[id] = TripEntry.forPlace(SavedPlace.fallback(id));
      }
    }
    _normalizeOrders();
  }

  static const storageKey = 'wander.trips.v1';

  final LinkedHashMap<String, TripEntry> _entries =
      LinkedHashMap<String, TripEntry>();

  List<TripEntry> get entries => List<TripEntry>.unmodifiable(_entries.values);

  /// 按日期、时间和手动顺序排序后的行程。
  List<TripEntry> get sortedEntries {
    final result = List<TripEntry>.from(entries);
    result.sort((a, b) {
      final aDate = a.date;
      final bDate = b.date;
      if (aDate == null && bDate != null) return 1;
      if (aDate != null && bDate == null) return -1;
      if (aDate != null && bDate != null) {
        final dateCompare = aDate.compareTo(bDate);
        if (dateCompare != 0) return dateCompare;
      }

      final orderCompare = a.order.compareTo(b.order);
      if (orderCompare != 0) return orderCompare;

      final aTime = a.hasTime ? a.hour! * 60 + a.minute! : null;
      final bTime = b.hasTime ? b.hour! * 60 + b.minute! : null;
      if (aTime == null && bTime != null) return 1;
      if (aTime != null && bTime == null) return -1;
      if (aTime != null && bTime != null && aTime != bTime) {
        return aTime.compareTo(bTime);
      }
      return 0;
    });
    return result;
  }

  List<SavedPlace> get places =>
      sortedEntries.map((entry) => entry.place).toList();

  Set<String> get ids => _entries.keys.toSet();

  int get count => _entries.length;

  bool contains(String id) => _entries.containsKey(id);

  bool isFavorite(String id) => contains(id);

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawItems = prefs.getStringList(storageKey) ?? const <String>[];
      _entries.clear();

      for (final raw in rawItems) {
        final trimmed = raw.trim();
        if (trimmed.isEmpty) continue;
        try {
          final json = jsonDecode(trimmed) as Map<String, dynamic>;
          final entry = TripEntry.fromJson(json);
          if (entry.place.id.isNotEmpty) {
            _entries[entry.place.id] = entry;
            continue;
          }
        } on Object {
          // 单条损坏时继续尝试旧版纯 ID 格式。
        }
        final place = SavedPlace.fallback(trimmed);
        _entries[place.id] = TripEntry.forPlace(place);
      }

      _normalizeOrders();
      notifyListeners();
    } on Object {
      // 无本地存储或解析失败时保持空行程，不阻断页面。
    }
  }

  /// 已存在则移除；不存在则加入。新加入的条目默认安排在今天。
  Future<void> togglePlace(SavedPlace place) async {
    if (_entries.remove(place.id) == null) {
      _entries[place.id] = TripEntry.forPlace(place);
      _normalizeOrders();
    }
    notifyListeners();
    await _persist();
  }

  /// 兼容只传 ID 或地点对象的旧调用。
  Future<void> toggle(Object value) async {
    if (value is SavedPlace) {
      await togglePlace(value);
    } else if (value is String) {
      await togglePlace(SavedPlace.fallback(value));
    } else {
      throw ArgumentError('toggle 只接受 SavedPlace、TripEntry 或 String ID');
    }
  }

  Future<void> addEntry(TripEntry entry) async {
    _entries[entry.place.id] = entry;
    _normalizeOrders();
    notifyListeners();
    await _persist();
  }

  /// 导入备份：默认按地点 ID 合并；[replace] 为真时先清空现有行程。
  Future<TripImportSummary> importEntries(
    List<TripEntry> incoming, {
    bool replace = false,
  }) async {
    if (incoming.isEmpty) {
      throw ArgumentError('importEntries 至少需要一条行程');
    }

    if (replace) _entries.clear();

    var added = 0;
    var updated = 0;
    for (final entry in incoming) {
      final exists = _entries.containsKey(entry.place.id);
      if (exists) {
        updated++;
      } else {
        added++;
      }
      _entries[entry.place.id] = entry;
    }

    _normalizeOrders();
    notifyListeners();
    await _persist();

    return TripImportSummary(
      imported: incoming.length,
      added: added,
      updated: updated,
      skipped: 0,
      replaced: replace,
    );
  }

  Future<void> updateEntry(TripEntry entry) async {
    final old = _entries[entry.place.id];
    if (old == null) return;

    var updated = entry;
    if (!_sameDate(old.date, entry.date)) {
      var maxOrder = -1;
      for (final candidate in sortedEntries) {
        if (_sameDate(candidate.date, entry.date)) {
          maxOrder = candidate.order > maxOrder
              ? candidate.order
              : maxOrder;
        }
      }
      updated = updated.copyWith(order: maxOrder + 1);
    }

    _entries[entry.place.id] = updated;
    _normalizeDateGroup(old.date);
    _normalizeDateGroup(entry.date);
    notifyListeners();
    await _persist();
  }

  /// 将一条行程移动到另一个自然日；时间、备注和交通方式保持不变。
  Future<bool> moveEntryDate(String id, DateTime date) async {
    final old = _entries[id];
    if (old == null || _sameDate(old.date, date)) return false;

    await updateEntry(
      old.copyWith(date: DateTime(date.year, date.month, date.day)),
    );
    return true;
  }

  Future<void> remove(String id) async {
    if (_entries.remove(id) == null) return;
    _normalizeOrders();
    notifyListeners();
    await _persist();
  }

  /// 在同一个日期分组内调整手动顺序。
  Future<void> reorderGroup(DateTime? date, int oldIndex, int newIndex) async {
    final group = sortedEntries
        .where((entry) => _sameDate(entry.date, date))
        .toList();
    if (oldIndex < 0 ||
        oldIndex >= group.length ||
        newIndex < 0 ||
        newIndex > group.length) {
      return;
    }
    if (newIndex > oldIndex) newIndex -= 1;

    final moved = group.removeAt(oldIndex);
    group.insert(newIndex, moved);
    for (var i = 0; i < group.length; i++) {
      final id = group[i].place.id;
      final current = _entries[id]!;
      _entries[id] = current.copyWith(order: i);
    }
    notifyListeners();
    await _persist();
  }

  bool _sameDate(DateTime? a, DateTime? b) {
    if (a == null || b == null) return a == b;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _normalizeDateGroup(DateTime? date) {
    final group = sortedEntries
        .where((entry) => _sameDate(entry.date, date))
        .toList();
    for (var i = 0; i < group.length; i++) {
      final id = group[i].place.id;
      final current = _entries[id]!;
      if (current.order != i) {
        _entries[id] = current.copyWith(order: i);
      }
    }
  }

  void _normalizeOrders() {
    var index = 0;
    for (final id in _entries.keys) {
      final entry = _entries[id]!;
      if (entry.order != index) {
        _entries[id] = entry.copyWith(order: index);
      }
      index++;
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = _entries.values
          .map((entry) => jsonEncode(entry.toJson()))
          .toList();
      await prefs.setStringList(storageKey, encoded);
    } on Object {
      // 持久化失败时内存状态仍可用于当前会话。
    }
  }
}

/// 行程状态的 InheritedNotifier 作用域。
class TripScope extends InheritedNotifier<TripModel> {
  const TripScope({super.key, required this.model, required super.child})
    : super(notifier: model);

  final TripModel model;

  static TripModel of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TripScope>();
    assert(scope != null, 'TripScope 未挂载，检查 WanderApp 的 build');
    return scope!.model;
  }
}
