import 'package:flutter/material.dart';

import '../../../core/app_state.dart';
import '../../../core/date_format.dart';
import '../../../core/tokens.dart';
import '../../../core/trips.dart';

/// P14 行程条目编辑弹层。
class TripEditorSheet extends StatefulWidget {
  const TripEditorSheet({super.key, required this.entry});

  final TripEntry entry;

  @override
  State<TripEditorSheet> createState() => _TripEditorSheetState();
}

class _TripEditorSheetState extends State<TripEditorSheet> {
  late DateTime? _date = widget.entry.date;
  late TimeOfDay? _time = widget.entry.hasTime
      ? TimeOfDay(hour: widget.entry.hour!, minute: widget.entry.minute!)
      : null;
  late final TextEditingController _noteController = TextEditingController(
    text: widget.entry.note,
  );
  late String _transportKey = widget.entry.transportKey;

  static const _transportKeys = [
    'trip_transport_walk',
    'trip_transport_subway',
    'trip_transport_bus',
    'trip_transport_taxi',
    'trip_transport_car',
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: context.tr('trip_date'),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
      helpText: context.tr('trip_time'),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _save() async {
    final model = TripScope.of(context);
    final updated = widget.entry.copyWith(
      date: _date,
      hour: _time?.hour,
      minute: _time?.minute,
      note: _noteController.text.trim(),
      transportKey: _transportKey,
      clearTime: _time == null,
    );
    await model.updateEntry(updated);
    if (!mounted) return;
    Navigator.of(context).pop('saved');
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('remove')),
        content: Text(context.tr('remove_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.tr('remove')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await TripScope.of(context).remove(widget.entry.place.id);
    if (!mounted) return;
    Navigator.of(context).pop('deleted');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lang = WScope.of(context).lang;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        WSize.pagePadding,
        WSpace.x4,
        WSize.pagePadding,
        WSpace.x4 + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('trip_edit'),
              style: WType.title.copyWith(color: scheme.onSurface),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: WSpace.x3),
            _FieldTile(
              icon: Icons.calendar_today_outlined,
              label: context.tr('trip_date'),
              value: WDateFmt.dateLabel(lang, _date),
              onTap: _pickDate,
            ),
            _FieldTile(
              icon: Icons.schedule_outlined,
              label: context.tr('trip_time'),
              value: _time == null
                  ? context.tr('trip_time_clear')
                  : WDateFmt.timeLabel(_time!.hour, _time!.minute),
              onTap: _pickTime,
              trailing: _time == null
                  ? null
                  : IconButton(
                      tooltip: context.tr('trip_time_clear'),
                      icon: const Icon(Icons.close, size: WSpace.x4),
                      onPressed: () => setState(() => _time = null),
                    ),
            ),
            const SizedBox(height: WSpace.x2),
            Text(
              context.tr('trip_transport'),
              style: WType.caption.copyWith(color: scheme.outline),
            ),
            const SizedBox(height: WSpace.x2),
            Wrap(
              spacing: WSpace.x2,
              runSpacing: WSpace.x2,
              children: [
                for (final key in _transportKeys)
                  ChoiceChip(
                    label: Text(
                      context.tr(key),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    selected: _transportKey == key,
                    onSelected: (_) => setState(() => _transportKey = key),
                  ),
              ],
            ),
            const SizedBox(height: WSpace.x3),
            TextField(
              controller: _noteController,
              minLines: 3,
              maxLines: 5,
              textInputAction: TextInputAction.newline,
              style: WType.body.copyWith(color: scheme.onSurface),
              decoration: InputDecoration(
                labelText: context.tr('trip_note'),
                hintText: context.tr('trip_note_hint'),
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(WRadius.r2),
                ),
              ),
            ),
            const SizedBox(height: WSpace.x4),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline),
                    label: Text(
                      context.tr('trip_delete'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(WSize.button),
                      foregroundColor: scheme.error,
                      side: BorderSide(color: scheme.error),
                    ),
                  ),
                ),
                const SizedBox(width: WSpace.x3),
                Expanded(
                  child: FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(WSize.button),
                    ),
                    child: Text(
                      context.tr('trip_save'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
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

class _FieldTile extends StatelessWidget {
  const _FieldTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(WRadius.r2),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: WSpace.x2),
        child: Row(
          children: [
            Icon(icon, size: WSpace.x4, color: scheme.secondary),
            const SizedBox(width: WSpace.x3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: WType.caption.copyWith(color: scheme.outline),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: WSpace.x1),
                  Text(
                    value,
                    style: WType.body.copyWith(color: scheme.onSurface),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
