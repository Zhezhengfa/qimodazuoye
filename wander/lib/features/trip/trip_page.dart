import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_state.dart';
import '../../core/date_format.dart';
import '../../core/tokens.dart';
import '../../core/trip_backup.dart';
import '../../core/trip_backup_files.dart';
import '../../core/trip_exporter.dart';
import '../../core/trip_share.dart';
import '../../core/trips.dart';
import '../map/map_page.dart';
import '../saved/saved_place_navigation.dart';
import 'trip_image_page.dart';
import 'widgets/trip_card.dart';
import 'widgets/trip_editor_sheet.dart';

/// P14 · 按日期分组的行程规划页。
class TripPage extends StatelessWidget {
  const TripPage({
    super.key,
    this.backupFiles = const TripBackupFiles(),
  });

  static const route = '/trips';

  final TripBackupFiles backupFiles;

  Future<void> _confirmRemove(
    BuildContext context,
    TripModel model,
    TripEntry entry,
  ) async {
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
    if (confirmed != true || !context.mounted) return;

    await model.remove(entry.place.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr('trip_removed'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Future<void> _editEntry(
    BuildContext context,
    TripModel model,
    TripEntry entry,
  ) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => TripEditorSheet(entry: entry),
    );
    if (result == null || !context.mounted) return;

    final messageKey = switch (result) {
      'saved' => 'trip_saved',
      'deleted' => 'trip_removed',
      _ => null,
    };
    if (messageKey == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr(messageKey),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Future<void> _moveDate(
    BuildContext context,
    TripModel model,
    TripEntry entry,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: entry.date ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: context.tr('trip_move_date'),
    );
    if (picked == null || !context.mounted) return;

    final moved = await model.moveEntryDate(entry.place.id, picked);
    if (!moved || !context.mounted) return;

    final dateLabel = WDateFmt.dateLabel(WScope.of(context).lang, picked);
    final message = context
        .tr('trip_moved')
        .replaceAll('{date}', dateLabel);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  String? _prepareExportText(
    BuildContext context,
    TripModel model,
    String lang,
  ) {
    final text = TripExporter.build(lang: lang, entries: model.sortedEntries);
    if (text.isNotEmpty) return text;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.tr('trip_export_empty'))));
    return null;
  }

  Future<void> _copyText(BuildContext context, String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('trip_export_success'))),
      );
    } on Object {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr('copy_failed'))));
    }
  }

  Future<void> _share(
    BuildContext context,
    TripModel model,
    String lang,
  ) async {
    final text = _prepareExportText(context, model, lang);
    if (text == null) return;

    final shared = await TripShareService.share(text);
    if (shared || !context.mounted) return;
    await _copyText(context, text);
  }

  Future<void> _copy(BuildContext context, TripModel model, String lang) async {
    final text = _prepareExportText(context, model, lang);
    if (text == null) return;
    await _copyText(context, text);
  }

  String _replacePlaceholders(String template, Map<String, String> values) {
    var result = template;
    values.forEach((key, value) {
      result = result.replaceAll('{$key}', value);
    });
    return result;
  }

  Future<void> _exportBackup(
    BuildContext context,
    TripModel model,
  ) async {
    final entries = model.sortedEntries;
    if (entries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('trip_export_empty'))),
      );
      return;
    }

    final content = const TripBackupCodec().encode(entries);
    try {
      await backupFiles.shareJson(content);
    } on Object {
      if (!context.mounted) return;
      await Clipboard.setData(ClipboardData(text: content));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('trip_backup_share_failed'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }
  }

  Future<void> _exportImage(
    BuildContext context,
    TripModel model,
    String lang,
  ) async {
    final entries = model.sortedEntries;
    if (entries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('trip_export_empty'))),
      );
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TripImagePreviewPage(
          entries: entries,
          lang: lang,
        ),
      ),
    );
  }

  Future<bool?> _chooseImportMode(
    BuildContext context, {
    required int currentCount,
    required TripBackupParseResult parsed,
  }) {
    final summary = _replacePlaceholders(
      context.tr('trip_import_summary'),
      {
        'count': '${parsed.entries.length}',
        'skipped': '${parsed.skipped}',
      },
    );

    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('trip_import_title')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(summary),
            if (currentCount > 0) ...[
              const SizedBox(height: WSpace.x2),
              Text(
                _replacePlaceholders(
                  context.tr('trip_import_replace_warning'),
                  {'current': '$currentCount'},
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(null),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.tr('trip_import_merge')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.tr('trip_import_replace')),
          ),
        ],
      ),
    );
  }

  Future<void> _importBackup(
    BuildContext context,
    TripModel model,
  ) async {
    String? raw;
    try {
      raw = await backupFiles.pickJson();
    } on Object {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('trip_import_file_error'))),
      );
      return;
    }

    if (raw == null) return;

    final TripBackupParseResult parsed;
    try {
      parsed = const TripBackupCodec().decode(raw);
    } on Object {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('trip_import_invalid'))),
      );
      return;
    }

    if (!context.mounted) return;
    final replace = await _chooseImportMode(
      context,
      currentCount: model.count,
      parsed: parsed,
    );
    if (replace == null || !context.mounted) return;

    final summary = await model.importEntries(
      parsed.entries,
      replace: replace,
    );
    if (!context.mounted) return;

    final message = _replacePlaceholders(
      context.tr('trip_import_success'),
      {
        'imported': '${summary.imported}',
        'added': '${summary.added}',
        'updated': '${summary.updated}',
      },
    );
    final skippedMessage = parsed.skipped > 0
        ? ' ${_replacePlaceholders(
            context.tr('trip_import_skipped'),
            {'skipped': '${parsed.skipped}'},
          )}'
        : '';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$message$skippedMessage',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildBackupMenu(
    BuildContext context,
    TripModel model,
    String lang,
  ) {
    return PopupMenuButton<String>(
      tooltip: context.tr('trip_backup_menu'),
      icon: const Icon(Icons.more_vert_outlined),
      onSelected: (value) {
        switch (value) {
          case 'image':
            _exportImage(context, model, lang);
          case 'export':
            _exportBackup(context, model);
          case 'import':
            _importBackup(context, model);
        }
      },
      itemBuilder: (menuContext) => [
        PopupMenuItem<String>(
          value: 'image',
          child: Row(
            children: [
              const Icon(Icons.image_outlined),
              const SizedBox(width: WSpace.x2),
              Expanded(
                child: Text(
                  menuContext.tr('trip_image_export'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'export',
          child: Row(
            children: [
              const Icon(Icons.file_download_outlined),
              const SizedBox(width: WSpace.x2),
              Expanded(
                child: Text(
                  menuContext.tr('trip_backup_export'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'import',
          child: Row(
            children: [
              const Icon(Icons.file_upload_outlined),
              const SizedBox(width: WSpace.x2),
              Expanded(
                child: Text(
                  menuContext.tr('trip_backup_import'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final model = TripScope.of(context);
    final lang = WScope.of(context).lang;
    final entries = model.sortedEntries;

    if (entries.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(context.tr('trip_title')),
          actions: [
            IconButton(
              tooltip: context.tr('route_open_trip'),
              icon: const Icon(Icons.route_outlined),
              onPressed: () => Navigator.of(context).pushNamed(MapPage.route),
            ),
            IconButton(
              tooltip: context.tr('trip_backup_import'),
              icon: const Icon(Icons.file_upload_outlined),
              onPressed: () => _importBackup(context, model),
            ),
          ],
        ),
        body: _TripEmptyState(
          title: context.tr('trip_empty'),
          hint: context.tr('trip_empty_hint'),
        ),
      );
    }

    final groups = <String?, List<TripEntry>>{};
    for (final entry in entries) {
      groups.putIfAbsent(entry.dateKey, () => <TripEntry>[]).add(entry);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('trip_title')),
        actions: [
          IconButton(
            tooltip: context.tr('route_open_trip'),
            icon: const Icon(Icons.route_outlined),
            onPressed: () => Navigator.of(context).pushNamed(MapPage.route),
          ),
          IconButton(
            tooltip: context.tr('trip_share'),
            icon: const Icon(Icons.ios_share_outlined),
            onPressed: () => _share(context, model, lang),
          ),
          IconButton(
            tooltip: context.tr('trip_export'),
            icon: const Icon(Icons.copy_outlined),
            onPressed: () => _copy(context, model, lang),
          ),
          _buildBackupMenu(context, model, lang),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          WSize.pagePadding,
          WSpace.x3,
          WSize.pagePadding,
          WSpace.x5,
        ),
        itemCount: groups.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: WSpace.x3),
              child: Text(
                context.tr('trip_reorder_hint'),
                style: WType.caption.copyWith(color: scheme.outline),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }

          final groupEntry = groups.entries.elementAt(index - 1);
          final date = groupEntry.value.first.date;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  top: WSpace.x2,
                  bottom: WSpace.x2,
                ),
                child: Text(
                  WDateFmt.dateLabel(lang, date),
                  style: WType.title.copyWith(color: scheme.onSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: groupEntry.value.length,
                onReorder: (oldIndex, newIndex) =>
                    model.reorderGroup(date, oldIndex, newIndex),
                itemBuilder: (context, itemIndex) {
                  final entry = groupEntry.value[itemIndex];
                  return Padding(
                    key: ValueKey(
                      '${entry.dateKey ?? 'unscheduled'}-${entry.place.id}',
                    ),
                    padding: const EdgeInsets.only(bottom: WSpace.x2),
                    child: TripCard(
                      entry: entry,
                      index: itemIndex,
                      onOpen: () => openSavedPlace(context, entry.place),
                      onEdit: () => _editEntry(context, model, entry),
                      onMoveDate: () => _moveDate(context, model, entry),
                      onDelete: () => _confirmRemove(context, model, entry),
                    ),
                  );
                },
              ),
              const SizedBox(height: WSpace.x2),
            ],
          );
        },
      ),
    );
  }
}

class _TripEmptyState extends StatelessWidget {
  const _TripEmptyState({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(WSize.pagePadding * 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.route_outlined,
              size: WSpace.x6 * 2,
              color: scheme.outline,
            ),
            const SizedBox(height: WSpace.x3),
            Text(
              title,
              style: WType.title.copyWith(color: scheme.onSurface),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: WSpace.x2),
            Text(
              hint,
              style: WType.caption.copyWith(color: scheme.outline),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
