import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 一条被收藏的翻译结果。
class TranslationEntry {
  const TranslationEntry({
    required this.id,
    required this.source,
    required this.target,
    required this.result,
    required this.savedAt,
  });

  factory TranslationEntry.create({
    required String source,
    required String target,
    required String result,
  }) {
    return TranslationEntry(
      id: '$target|${source.trim()}',
      source: source.trim(),
      target: target,
      result: result,
      savedAt: DateTime.now().toIso8601String(),
    );
  }

  factory TranslationEntry.fromJson(Map<String, dynamic> json) {
    return TranslationEntry(
      id: json['id']?.toString() ?? '',
      source: json['source']?.toString() ?? '',
      target: json['target']?.toString() ?? 'en',
      result: json['result']?.toString() ?? '',
      savedAt: json['savedAt']?.toString() ?? '',
    );
  }

  final String id;
  final String source;
  final String target;
  final String result;
  final String savedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'source': source,
        'target': target,
        'result': result,
        'savedAt': savedAt,
      };
}

/// 翻译收藏集合，使用 SharedPreferences 持久化。
class TranslationFavoritesModel extends ChangeNotifier {
  TranslationFavoritesModel({
    List<TranslationEntry>? initialEntries,
    this.persistenceKey = storageKey,
  }) : _entries = [...?initialEntries];

  static const storageKey = 'wander.translations.v1';

  final String persistenceKey;
  final List<TranslationEntry> _entries;

  List<TranslationEntry> get entries => List.unmodifiable(_entries);
  int get count => _entries.length;

  bool containsId(String id) => _entries.any((entry) => entry.id == id);

  bool contains(String source, String target) =>
      containsId('$target|${source.trim()}');

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(persistenceKey) ?? const <String>[];
      _entries
        ..clear()
        ..addAll(raw.map((item) {
          try {
            return TranslationEntry.fromJson(
              jsonDecode(item) as Map<String, dynamic>,
            );
          } on Object {
            return null;
          }
        }).whereType<TranslationEntry>().where((entry) =>
            entry.id.isNotEmpty &&
            entry.source.isNotEmpty &&
            entry.result.isNotEmpty));
      notifyListeners();
    } on Object {
      // 本地存储不可用时保留内存数据，不阻断翻译功能。
    }
  }

  /// 已存在则删除；不存在则新增。返回操作后是否处于收藏状态。
  Future<bool> toggle(TranslationEntry entry) async {
    final existingIndex =
        _entries.indexWhere((item) => item.id == entry.id);
    if (existingIndex >= 0) {
      _entries.removeAt(existingIndex);
      notifyListeners();
      await _persist();
      return false;
    }

    _entries.insert(0, entry);
    notifyListeners();
    unawaited(_persist());
    return true;
  }

  /// 翻译结果更新时同步已收藏条目，避免收藏的是过期译文。
  Future<void> upsert(TranslationEntry entry) async {
    final index = _entries.indexWhere((item) => item.id == entry.id);
    if (index < 0) return;
    _entries[index] = entry;
    notifyListeners();
    unawaited(_persist());
  }

  Future<void> remove(String id) async {
    final before = _entries.length;
    _entries.removeWhere((entry) => entry.id == id);
    if (_entries.length == before) return;
    notifyListeners();
    unawaited(_persist());
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        persistenceKey,
        _entries.map((entry) => jsonEncode(entry.toJson())).toList(),
      );
    } on Object {
      // 持久化失败时当前会话仍可使用。
    }
  }
}

/// 翻译收藏状态作用域。
class TranslationFavoritesScope
    extends InheritedNotifier<TranslationFavoritesModel> {
  const TranslationFavoritesScope({
    super.key,
    required this.model,
    required super.child,
  }) : super(notifier: model);

  final TranslationFavoritesModel model;

  static TranslationFavoritesModel of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<TranslationFavoritesScope>();
    assert(scope != null, 'TranslationFavoritesScope 未挂载');
    return scope!.model;
  }
}
