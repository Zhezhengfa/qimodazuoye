import 'package:flutter/material.dart';

import '../../../core/app_state.dart';
import '../../../core/date_format.dart';
import '../../../core/saved_places.dart';
import '../../../core/tokens.dart';
import '../../../core/trips.dart';

/// 行程分组中的单条安排。
class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.entry,
    required this.index,
    required this.onOpen,
    required this.onEdit,
    required this.onMoveDate,
    required this.onDelete,
  });

  final TripEntry entry;
  final int index;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onMoveDate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lang = WScope.of(context).lang;
    final place = entry.place;
    final time = WDateFmt.timeLabel(entry.hour, entry.minute);

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(WRadius.r3),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            WSpace.x3,
            WSpace.x2,
            WSpace.x1,
            WSpace.x2,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: WSpace.x1),
                child: CircleAvatar(
                  radius: WSpace.x4,
                  backgroundColor: scheme.surfaceContainerHighest,
                  child: Icon(
                    place.type == SavedPlaceType.city
                        ? Icons.location_city_outlined
                        : Icons.place_outlined,
                    size: WSpace.x4,
                    color: scheme.secondary,
                  ),
                ),
              ),
              const SizedBox(width: WSpace.x3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(place.titleKey),
                      style: WType.body.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (place.romaKey != null) ...[
                      const SizedBox(height: WSpace.x1),
                      Text(
                        context.tr(place.romaKey!),
                        style: WType.caption.copyWith(color: scheme.outline),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: WSpace.x2),
                    Wrap(
                      spacing: WSpace.x2,
                      runSpacing: WSpace.x1,
                      children: [
                        _MetaChip(
                          icon: Icons.calendar_today_outlined,
                          text: WDateFmt.shortDateLabel(lang, entry.date),
                          tooltip: context.tr('trip_move_date'),
                          onTap: onMoveDate,
                        ),
                        if (time.isNotEmpty)
                          _MetaChip(icon: Icons.access_time, text: time),
                        _MetaChip(
                          icon: Icons.directions_walk_outlined,
                          text: context.tr(entry.transportKey),
                        ),
                      ],
                    ),
                    if (entry.note.trim().isNotEmpty) ...[
                      const SizedBox(height: WSpace.x2),
                      Text(
                        entry.note.trim(),
                        style: WType.caption.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: context.tr('trip_edit'),
                    visualDensity: VisualDensity.compact,
                    iconSize: WSpace.x4,
                    icon: Icon(Icons.edit_outlined, color: scheme.secondary),
                    onPressed: onEdit,
                  ),
                  IconButton(
                    tooltip: context.tr('remove'),
                    visualDensity: VisualDensity.compact,
                    iconSize: WSpace.x4,
                    icon: Icon(Icons.delete_outline, color: scheme.outline),
                    onPressed: onDelete,
                  ),
                  ReorderableDragStartListener(
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: WSpace.x1,
                        vertical: WSpace.x1,
                      ),
                      child: Icon(
                        Icons.drag_indicator,
                        size: WSpace.x4,
                        color: scheme.outline,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.text,
    this.tooltip,
    this.onTap,
  });

  final IconData icon;
  final String text;
  final String? tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: WSpace.x3, color: scheme.outline),
        const SizedBox(width: WSpace.x1),
        Flexible(
          child: Text(
            text,
            style: WType.caption.copyWith(color: scheme.outline),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    if (onTap == null) return content;

    return Tooltip(
      message: tooltip ?? text,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(WRadius.r1),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: WSpace.x1),
          child: content,
        ),
      ),
    );
  }
}
