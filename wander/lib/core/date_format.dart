import '../core/i18n.dart';

/// 行程日期与时间的本地化格式。
class WDateFmt {
  WDateFmt._();

  static String dateLabel(String lang, DateTime? date) {
    if (date == null) return AppStrings.of(lang, 'trip_unscheduled');

    final month = AppStrings.of(lang, 'month_${date.month}');
    final weekday = AppStrings.of(lang, 'weekday_${date.weekday}');
    switch (lang) {
      case 'en':
        return '$month ${date.day} · $weekday';
      case 'ko':
        return '$month ${date.day}일 $weekday';
      default:
        return '$month${date.day}日 $weekday';
    }
  }

  static String shortDateLabel(String lang, DateTime? date) {
    if (date == null) return AppStrings.of(lang, 'trip_unscheduled');

    final month = AppStrings.of(lang, 'month_${date.month}');
    switch (lang) {
      case 'en':
        return '$month ${date.day}';
      case 'ko':
        return '$month ${date.day}일';
      default:
        return '$month${date.day}日';
    }
  }

  static String timeLabel(int? hour, int? minute) {
    if (hour == null || minute == null) return '';
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
