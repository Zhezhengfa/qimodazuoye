import 'package:flutter/material.dart';

import '../../../core/app_state.dart';
import '../../../core/tokens.dart';

/// P9 时区城市行。
class TimezoneCityRow extends StatelessWidget {
  const TimezoneCityRow({
    super.key,
    required this.name,
    required this.period,
    required this.time,
    required this.diff,
    required this.highlight,
    required this.divider,
    this.removable = false,
    this.onDelete,
  });

  final String name;
  final String period;
  final String time;
  final String diff;
  final bool highlight;
  final bool divider;
  final bool removable;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: WSize.listItem),
      padding: EdgeInsets.only(
        left: WSpace.x4,
        right: removable ? WSpace.x1 : WSpace.x4,
      ),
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
                  name,
                  style: WType.body.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: WSpace.x1),
                Text(
                  period,
                  style: WType.caption.copyWith(color: scheme.outline),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: WSpace.x2),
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
          _DiffChip(text: '${diff}h', highlight: highlight),
          if (removable)
            IconButton(
              tooltip: context.tr('remove'),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              iconSize: WSpace.x4,
              icon: Icon(Icons.close, color: scheme.outline),
              onPressed: onDelete,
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
        horizontal: WSpace.x2,
        vertical: WSpace.x1 / 2,
      ),
      decoration: BoxDecoration(
        color: highlight ? scheme.surface : scheme.surfaceContainerHighest,
        border: Border.all(color: highlight ? scheme.primary : scheme.outline),
        borderRadius: BorderRadius.circular(WRadius.pill),
      ),
      child: Text(
        text,
        style: WType.caption.copyWith(
          color: highlight ? scheme.primary : scheme.onSurface,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// 添加时区城市的底部表单。
class AddTimezoneCitySheet extends StatefulWidget {
  const AddTimezoneCitySheet({super.key, required this.onAdd});

  final void Function(String name, int offsetHours) onAdd;

  static Future<void> show(
    BuildContext context, {
    required void Function(String name, int offsetHours) onAdd,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddTimezoneCitySheet(onAdd: onAdd),
    );
  }

  @override
  State<AddTimezoneCitySheet> createState() => _AddTimezoneCitySheetState();
}

class _AddTimezoneCitySheetState extends State<AddTimezoneCitySheet> {
  final _controller = TextEditingController();
  int _offset = 0;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = context.tr('tz_name_required'));
      return;
    }
    widget.onAdd(name, _offset);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final offsetLabel = _offset >= 0 ? '+$_offset' : '−${-_offset}';
    return Padding(
      padding: EdgeInsets.fromLTRB(
        WSize.pagePadding,
        WSpace.x4,
        WSize.pagePadding,
        WSpace.x4 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('add_city'),
            style: WType.title.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: WSpace.x3),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: 24,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_errorText != null) setState(() => _errorText = null);
            },
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: context.tr('tz_name_hint'),
              errorText: _errorText,
              counterText: '',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: WSpace.x2),
          Text(
            '${context.tr('tz_offset')}  UTC$offsetLabel',
            style: WType.body.copyWith(color: scheme.onSurface),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Slider(
            value: _offset.toDouble(),
            min: -12,
            max: 14,
            divisions: 26,
            label: 'UTC$offsetLabel',
            onChanged: (value) => setState(() => _offset = value.round()),
          ),
          const SizedBox(height: WSpace.x2),
          FilledButton(
            onPressed: _submit,
            child: Text(
              context.tr('confirm'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
