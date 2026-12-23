import 'package:flutter/material.dart';

import '../../../core/app_state.dart';
import '../../../core/date_format.dart';
import '../../../core/tokens.dart';
import '../../../core/trips.dart';

/// 用于系统分享的行程长图卡片；始终使用浅色纸感配色。
class TripShareCard extends StatelessWidget {
  const TripShareCard({
    super.key,
    required this.entries,
    required this.lang,
  });

  final List<TripEntry> entries;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final groups = <String?, List<TripEntry>>{};
    for (final entry in entries) {
      groups.putIfAbsent(entry.dateKey, () => <TripEntry>[]).add(entry);
    }

    return Container(
      width: WSize.canvasW - WSize.pagePadding * 2,
      padding: const EdgeInsets.all(WSpace.x5),
      decoration: BoxDecoration(
        color: WColor.surface,
        borderRadius: BorderRadius.circular(WRadius.r4),
        border: Border.all(color: WColor.outline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.route_outlined,
                size: WSpace.x5,
                color: WColor.primary,
              ),
              const SizedBox(width: WSpace.x2),
              Expanded(
                child: Text(
                  context.tr('trip_export_title'),
                  style: WType.h2.copyWith(color: WColor.onSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: WSpace.x1),
          Text(
            '${entries.length} ${context.tr('route_stops')}',
            style: WType.caption.copyWith(color: WColor.outline),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: WSpace.x3),
          Divider(height: 1, color: WColor.outline),
          const SizedBox(height: WSpace.x3),
          for (final group in groups.entries) ...[
            Text(
              WDateFmt.dateLabel(lang, group.value.first.date),
              style: WType.title.copyWith(color: WColor.secondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: WSpace.x2),
            for (var i = 0; i < group.value.length; i++)
              _ShareEntry(
                entry: group.value[i],
                index: i,
              ),
            const SizedBox(height: WSpace.x3),
          ],
          Divider(height: 1, color: WColor.outline),
          const SizedBox(height: WSpace.x2),
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('trip_image_footer'),
                  style: WType.caption.copyWith(color: WColor.outline),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                WDateFmt.dateLabel(lang, DateTime.now()),
                style: WType.caption.copyWith(color: WColor.outline),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ShareEntry extends StatelessWidget {
  const _ShareEntry({required this.entry, required this.index});

  final TripEntry entry;
  final int index;

  @override
  Widget build(BuildContext context) {
    final time = WDateFmt.timeLabel(entry.hour, entry.minute);
    final transport = context.tr(entry.transportKey);
    final note = entry.note.trim();

    return Padding(
      padding: const EdgeInsets.only(bottom: WSpace.x2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: WSpace.x4,
            height: WSpace.x4,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: WColor.primary,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}',
              style: WType.caption.copyWith(
                color: WColor.onPrimary,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: WSpace.x2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr(entry.place.titleKey),
                  style: WType.body.copyWith(
                    color: WColor.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: WSpace.x1),
                Text(
                  [
                    if (time.isNotEmpty) time,
                    transport,
                  ].join(' · '),
                  style: WType.caption.copyWith(color: WColor.outline),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (note.isNotEmpty) ...[
                  const SizedBox(height: WSpace.x1),
                  Text(
                    note,
                    style: WType.caption.copyWith(color: WColor.onSurface),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
