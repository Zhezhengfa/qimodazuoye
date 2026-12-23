import 'date_format.dart';
import 'i18n.dart';
import 'trips.dart';

/// 将行程条目整理成可复制、可分享的纯文本。
class TripExporter {
  TripExporter._();

  static String build({
    required String lang,
    required List<TripEntry> entries,
  }) {
    if (entries.isEmpty) return '';

    final lines = <String>[AppStrings.of(lang, 'trip_export_title')];
    String? currentDateKey;

    for (final entry in entries) {
      final dateKey = entry.dateKey;
      if (dateKey != currentDateKey) {
        currentDateKey = dateKey;
        lines
          ..add('')
          ..add(WDateFmt.dateLabel(lang, entry.date));
      }

      final time = WDateFmt.timeLabel(entry.hour, entry.minute);
      final title = AppStrings.of(lang, entry.place.titleKey);
      lines.add(time.isEmpty ? title : '$time $title');

      final transport = AppStrings.of(lang, entry.transportKey);
      lines.add('${AppStrings.of(lang, 'trip_export_transport')}: $transport');

      final note = entry.note.trim();
      if (note.isNotEmpty) {
        lines.add('${AppStrings.of(lang, 'trip_export_note')}: $note');
      }
    }

    return lines.join('\n').trim();
  }
}
