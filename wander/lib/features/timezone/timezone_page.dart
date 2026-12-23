import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/timezone_cities.dart';
import '../../core/tokens.dart';
import 'widgets/timezone_widgets.dart';

/// p9 · 时区
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P9:START --> 段。
class TimezonePage extends StatefulWidget {
  const TimezonePage({super.key});

  static const route = '/p9';

  @override
  State<TimezonePage> createState() => _TimezonePageState();
}

class _TimezonePageState extends State<TimezonePage> {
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

  Future<void> _addCity(TimezoneCitiesModel model) async {
    await AddTimezoneCitySheet.show(
      context,
      onAdd: (name, offset) async {
        await model.addCustom(name: name, offsetHours: offset);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('tz_added'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmRemove(
    TimezoneCitiesModel model,
    TimezoneCity city,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.tr('remove')),
        content: Text(dialogContext.tr('tz_remove_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.tr('remove')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await model.remove(city.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr('removed'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cities = TimezoneCitiesScope.of(context).cities;
    final model = TimezoneCitiesScope.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(context.tr('p9_title')),
        actions: [
          IconButton(
            onPressed: () => _addCity(model),
            icon: const Icon(Icons.add),
          ),
          const SizedBox(width: WSpace.x2),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          WSize.pagePadding,
          WSpace.x2,
          WSize.pagePadding,
          WSpace.x5,
        ),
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
                        _HomePill(text: context.tr('city_home')),
                        Text(
                          context.tr('now'),
                          style: WType.caption.copyWith(color: scheme.outline),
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
                  for (var i = 0; i < cities.length; i++)
                    Builder(
                      builder: (context) {
                        final city = cities[i];
                        final time = _shift(
                          city.displayTime(context),
                          _offset.round(),
                        );
                        final period = city.periodKey != null
                            ? context.tr(city.periodKey!)
                            : city.periodForTime(context, time);
                        return TimezoneCityRow(
                          name: city.displayName(context),
                          period: period,
                          time: time,
                          diff: city.offsetLabel,
                          highlight: city.highlight,
                          divider: i < cities.length - 1,
                          removable: city.removable,
                          onDelete: () => _confirmRemove(model, city),
                        );
                      },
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
                onChanged: (value) => setState(() => _offset = value),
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

class _HomePill extends StatelessWidget {
  const _HomePill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WSpace.x3,
        vertical: WSpace.x1,
      ),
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
