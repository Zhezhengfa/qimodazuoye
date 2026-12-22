import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/tokens.dart';

/// p9 · 时区
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P9:START --> 段。
class TimezonePage extends StatefulWidget {
  const TimezonePage({super.key});

  static const route = '/p9';

  @override
  State<TimezonePage> createState() => _TimezonePageState();
}

class _TimezonePageState extends State<TimezonePage> {
  static const _cities = [
    _City('tz_city1', 'tz_day', 'tz_time1', 'tz_diff1', true),
    _City('tz_city2', 'tz_dawn', 'tz_time2', 'tz_diff2', false),
    _City('tz_city3', 'tz_night', 'tz_time3', 'tz_diff3', false),
  ];

  double _offset = 0;

  String _shift(String time, int hours) {
    final parts = time.split(':');
    final base = int.parse(parts[0]) * 60 + int.parse(parts[1]);
    var total = (base + hours * 60) % 1440;
    if (total < 0) total += 1440;
    final h = (total ~/ 60).toString().padLeft(2, '0');
    final m = (total % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(context.tr('p9_title')),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.add)),
          const SizedBox(width: WSpace.x2),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
            WSize.pagePadding, WSpace.x2, WSize.pagePadding, WSpace.x5),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(WSpace.x5),
                child: Column(
                  children: [
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: WSpace.x2,
                      children: [
                        _Pill(text: context.tr('city_home')),
                        Text(
                          context.tr('now'),
                          style:
                              WType.caption.copyWith(color: scheme.outline),
                        ),
                      ],
                    ),
                    const SizedBox(height: WSpace.x3),
                    Text(
                      context.tr('main_time'),
                      style: WType.h1.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: WSpace.x1),
                    Text(
                      context.tr('main_date'),
                      style: WType.caption.copyWith(color: scheme.outline),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: WSpace.x4),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < _cities.length; i++)
                    _CityRow(
                      city: _cities[i],
                      time: _shift(context.tr(_cities[i].timeKey),
                          _offset.round()),
                      divider: i < _cities.length - 1,
                    ),
                ],
              ),
            ),
            const SizedBox(height: WSpace.x5),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: WSpace.x1 / 2,
                activeTrackColor: scheme.outline,
                inactiveTrackColor: scheme.outline,
                thumbColor: scheme.primary,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: WSpace.x2 - 1,
                ),
                overlayShape: SliderComponentShape.noOverlay,
              ),
              child: Slider(
                value: _offset,
                min: -12,
                max: 12,
                divisions: 24,
                onChanged: (v) => setState(() => _offset = v),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr('drag_range'),
                    style: WType.caption.copyWith(color: scheme.outline),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: WSpace.x2),
                Expanded(
                  child: Text(
                    context.tr('drag_hint'),
                    style: WType.caption.copyWith(color: scheme.outline),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _City {
  const _City(this.cityKey, this.periodKey, this.timeKey, this.diffKey,
      this.highlight);

  final String cityKey;
  final String periodKey;
  final String timeKey;
  final String diffKey;
  final bool highlight;
}

class _CityRow extends StatelessWidget {
  const _CityRow({
    required this.city,
    required this.time,
    required this.divider,
  });

  final _City city;
  final String time;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: WSize.listItem,
      padding: const EdgeInsets.symmetric(horizontal: WSpace.x4),
      decoration: BoxDecoration(
        border: divider
            ? Border(bottom: BorderSide(color: scheme.outline))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr(city.cityKey),
                  style: WType.body.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: WSpace.x1),
                Text(
                  context.tr(city.periodKey),
                  style: WType.caption.copyWith(color: scheme.outline),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: WSpace.x3),
          Expanded(
            flex: 2,
            child: Text(
              time,
              textAlign: TextAlign.end,
              style: WType.body.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: WSpace.x2),
          _DiffChip(
            text: '${context.tr(city.diffKey)}h',
            highlight: city.highlight,
          ),
        ],
      ),
    );
  }
}

class _DiffChip extends StatelessWidget {
  const _DiffChip({required this.text, required this.highlight});

  final String text;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: WSpace.x2, vertical: WSpace.x1),
      decoration: BoxDecoration(
        color: highlight ? scheme.surface : scheme.surfaceContainerHighest,
        border: Border.all(
            color: highlight ? scheme.primary : scheme.outline),
        borderRadius: BorderRadius.circular(WRadius.pill),
      ),
      child: Text(
        text,
        style: WType.caption.copyWith(
            color: highlight ? scheme.primary : scheme.onSurface),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: WSpace.x3, vertical: WSpace.x1),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(WRadius.pill),
      ),
      child: Text(
        text,
        style: WType.caption.copyWith(color: scheme.onSurface),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
