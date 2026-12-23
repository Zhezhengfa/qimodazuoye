import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_state.dart';

/// 时区页中的一个城市。
///
/// 内置城市使用 i18n 键；用户添加的城市保存输入的原始名称。
class TimezoneCity {
  const TimezoneCity({
    required this.id,
    required this.baseTime,
    required this.offsetHours,
    this.nameKey,
    this.name = '',
    this.periodKey,
    this.timeKey,
    this.highlight = false,
    this.removable = true,
  });

  factory TimezoneCity.fromJson(Map<String, dynamic> json) {
    return TimezoneCity(
      id: json['id']?.toString() ?? '',
      nameKey: json['nameKey']?.toString(),
      name: json['name']?.toString() ?? '',
      periodKey: json['periodKey']?.toString(),
      timeKey: json['timeKey']?.toString(),
      baseTime: json['baseTime']?.toString() ?? '00:00',
      offsetHours: (json['offsetHours'] as num?)?.toInt() ?? 0,
      highlight: json['highlight'] == true,
      removable: json['removable'] != false,
    );
  }

  factory TimezoneCity.custom({
    required String name,
    required int offsetHours,
  }) {
    final now = DateTime.now().toUtc().add(Duration(hours: offsetHours));
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    return TimezoneCity(
      id: 'custom_${now.microsecondsSinceEpoch}',
      name: name.trim(),
      baseTime: '$hour:$minute',
      offsetHours: offsetHours,
    );
  }

  final String id;
  final String? nameKey;
  final String name;
  final String? periodKey;
  final String? timeKey;
  final String baseTime;
  final int offsetHours;
  final bool highlight;
  final bool removable;

  String displayName(BuildContext context) {
    if (nameKey != null) return context.tr(nameKey!);
    return name;
  }

  String displayTime(BuildContext context) {
    if (timeKey != null) return context.tr(timeKey!);
    return baseTime;
  }

  String periodForTime(BuildContext context, String time) {
    final hour = int.tryParse(time.split(':').first) ?? 0;
    if (hour >= 5 && hour < 11) return context.tr('tz_dawn');
    if (hour >= 11 && hour < 17) return context.tr('tz_day');
    return context.tr('tz_night');
  }

  String get offsetLabel =>
      offsetHours >= 0 ? '+$offsetHours' : '−${-offsetHours}';

  Map<String, dynamic> toJson() => {
    'id': id,
    if (nameKey != null) 'nameKey': nameKey,
    'name': name,
    if (periodKey != null) 'periodKey': periodKey,
    if (timeKey != null) 'timeKey': timeKey,
    'baseTime': baseTime,
    'offsetHours': offsetHours,
    'highlight': highlight,
    'removable': removable,
  };
}

/// 时区城市集合，负责本地增删和恢复。
class TimezoneCitiesModel extends ChangeNotifier {
  TimezoneCitiesModel({
    List<TimezoneCity>? initialCities,
    this.persistenceKey = storageKey,
  }) : _cities = [...?initialCities];

  static const storageKey = 'wander.timezone-cities.v1';

  final String persistenceKey;
  final List<TimezoneCity> _cities;

  List<TimezoneCity> get cities => List.unmodifiable(_cities);
  int get count => _cities.length;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(persistenceKey);
      if (raw == null) {
        _cities
          ..clear()
          ..addAll(defaultTimezoneCities);
        notifyListeners();
        return;
      }

      final parsed = raw
          .map((item) {
            try {
              return TimezoneCity.fromJson(
                jsonDecode(item) as Map<String, dynamic>,
              );
            } on Object {
              return null;
            }
          })
          .whereType<TimezoneCity>()
          .where((city) => city.id.isNotEmpty);

      _cities
        ..clear()
        ..addAll(parsed.isEmpty ? defaultTimezoneCities : parsed);
      notifyListeners();
    } on Object {
      _cities
        ..clear()
        ..addAll(defaultTimezoneCities);
      notifyListeners();
    }
  }

  Future<void> addCustom({
    required String name,
    required int offsetHours,
  }) async {
    final city = TimezoneCity.custom(name: name, offsetHours: offsetHours);
    _cities.add(city);
    notifyListeners();
    await _persist();
  }

  Future<void> remove(String id) async {
    final before = _cities.length;
    _cities.removeWhere((city) => city.id == id && city.removable);
    if (_cities.length == before) return;
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        persistenceKey,
        _cities.map((city) => jsonEncode(city.toJson())).toList(),
      );
    } on Object {
      // 持久化失败时，当前会话仍可使用。
    }
  }
}

/// P9 内置示例城市。
const List<TimezoneCity> defaultTimezoneCities = [
  TimezoneCity(
    id: 'tz_tokyo',
    nameKey: 'tz_city1',
    periodKey: 'tz_day',
    timeKey: 'tz_time1',
    baseTime: '15:20',
    offsetHours: 1,
    highlight: true,
    removable: false,
  ),
  TimezoneCity(
    id: 'tz_paris',
    nameKey: 'tz_city2',
    periodKey: 'tz_dawn',
    timeKey: 'tz_time2',
    baseTime: '07:20',
    offsetHours: -7,
  ),
  TimezoneCity(
    id: 'tz_new_york',
    nameKey: 'tz_city3',
    periodKey: 'tz_night',
    timeKey: 'tz_time3',
    baseTime: '00:20',
    offsetHours: -13,
  ),
];

/// 时区状态作用域。
class TimezoneCitiesScope extends InheritedNotifier<TimezoneCitiesModel> {
  const TimezoneCitiesScope({
    super.key,
    required this.model,
    required super.child,
  }) : super(notifier: model);

  final TimezoneCitiesModel model;

  static TimezoneCitiesModel of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<TimezoneCitiesScope>();
    assert(scope != null, 'TimezoneCitiesScope 未挂载');
    return scope!.model;
  }
}
