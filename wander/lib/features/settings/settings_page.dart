import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/data/network.dart';
import '../../core/data/packs.dart';
import '../../core/i18n.dart';
import '../../core/tokens.dart';
import '../packs/offline_packs_page.dart';
import 'legal_pages.dart';

/// p12 · 设置与关于
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P12:START --> 段。
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const route = '/p12';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final settings = WScope.of(context);
    final languageValue = AppStrings.labels[settings.lang] ?? settings.lang;
    final themeValue = switch (settings.themeMode) {
      ThemeMode.light => context.tr('theme_light'),
      ThemeMode.dark => context.tr('theme_dark'),
      ThemeMode.system => context.tr('s_theme_val'),
    };

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(context.tr('settings')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          WSize.pagePadding,
          WSpace.x2,
          WSize.pagePadding,
          WSpace.x5,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: WSpace.x1),
              child: Text(
                context.tr('group_general'),
                style: WType.caption.copyWith(color: scheme.outline),
              ),
            ),
            const SizedBox(height: WSpace.x2),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _SettingRow(
                    title: context.tr('s_lang'),
                    value: languageValue,
                    icon: Icons.expand_more,
                    divider: true,
                    onTap: () => _showLanguageSheet(context),
                  ),
                  _SettingRow(
                    title: context.tr('s_theme'),
                    value: themeValue,
                    icon: Icons.expand_more,
                    divider: true,
                    onTap: () => _showThemeSheet(context),
                  ),
                  _SettingRow(
                    title: context.tr('s_pack'),
                    valueWidget: const _PackSettingValue(),
                    icon: Icons.expand_more,
                    divider: false,
                    onTap: () => Navigator.of(context)
                        .pushNamed(OfflinePacksPage.route),
                  ),
                ],
              ),
            ),
            const SizedBox(height: WSpace.x5),
            Padding(
              padding: const EdgeInsets.only(left: WSpace.x1),
              child: Text(
                context.tr('group_about'),
                style: WType.caption.copyWith(color: scheme.outline),
              ),
            ),
            const SizedBox(height: WSpace.x2),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _SettingRow(
                    title: context.tr('a_version'),
                    value: context.tr('version_val'),
                    divider: true,
                    onTap: () => showAboutDialog(
                      context: context,
                      applicationName: 'Wander',
                      applicationVersion: context.tr('version_val'),
                      applicationLegalese: context.tr('about_legalese'),
                    ),
                  ),
                  _SettingRow(
                    title: context.tr('a_license'),
                    icon: Icons.chevron_right,
                    divider: true,
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: 'Wander',
                      applicationVersion: context.tr('version_val'),
                      applicationLegalese: context.tr('about_legalese'),
                    ),
                  ),
                  _SettingRow(
                    title: context.tr('a_terms'),
                    icon: Icons.chevron_right,
                    divider: true,
                    onTap: () =>
                        Navigator.of(context).pushNamed(TermsPage.route),
                  ),
                  _SettingRow(
                    title: context.tr('a_privacy'),
                    icon: Icons.chevron_right,
                    divider: false,
                    onTap: () =>
                        Navigator.of(context).pushNamed(PrivacyPage.route),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageSheet(BuildContext context) {
    final settings = WScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        final scheme = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  WSpace.x4,
                  WSpace.x4,
                  WSpace.x4,
                  WSpace.x1,
                ),
                child: Text(
                  sheetContext.tr('s_lang'),
                  style: WType.title.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (final code in AppStrings.supported)
                RadioListTile<String>(
                  value: code,
                  groupValue: settings.lang,
                  activeColor: scheme.primary,
                  title: Text(
                    AppStrings.labels[code] ?? code,
                    style: WType.body.copyWith(color: scheme.onSurface),
                  ),
                  onChanged: (value) {
                    if (value == null) return;
                    Navigator.of(sheetContext).pop();
                    settings.setLang(value);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _showThemeSheet(BuildContext context) {
    final settings = WScope.of(context);
    const options = <ThemeMode, String>{
      ThemeMode.light: 'theme_light',
      ThemeMode.dark: 'theme_dark',
      ThemeMode.system: 's_theme_val',
    };

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        final scheme = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  WSpace.x4,
                  WSpace.x4,
                  WSpace.x4,
                  WSpace.x1,
                ),
                child: Text(
                  sheetContext.tr('s_theme'),
                  style: WType.title.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (final entry in options.entries)
                RadioListTile<ThemeMode>(
                  value: entry.key,
                  groupValue: settings.themeMode,
                  activeColor: scheme.primary,
                  title: Text(
                    sheetContext.tr(entry.value),
                    style: WType.body.copyWith(color: scheme.onSurface),
                  ),
                  onChanged: (value) {
                    if (value == null) return;
                    Navigator.of(sheetContext).pop();
                    settings.setTheme(value);
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.title,
    required this.divider,
    required this.onTap,
    this.value,
    this.valueWidget,
    this.icon,
  });

  final String title;
  final String? value;
  final Widget? valueWidget;
  final IconData? icon;
  final bool divider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Container(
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
              child: Text(
                title,
                style: WType.body.copyWith(color: scheme.onSurface),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (valueWidget != null) ...[
              const SizedBox(width: WSpace.x2),
              Flexible(child: valueWidget!),
            ] else if (value != null) ...[
              const SizedBox(width: WSpace.x2),
              Flexible(
                child: Text(
                  value!,
                  textAlign: TextAlign.end,
                  style: WType.body.copyWith(color: scheme.outline),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            if (icon != null) ...[
              const SizedBox(width: WSpace.x2),
              Icon(icon, size: WSpace.x5, color: scheme.outline),
            ],
          ],
        ),
      ),
    );
  }
}

class _PackSettingValue extends StatefulWidget {
  const _PackSettingValue();

  @override
  State<_PackSettingValue> createState() => _PackSettingValueState();
}

class _PackSettingValueState extends State<_PackSettingValue> {
  late PackController _packs;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _packs = ServicesScope.of(context).packs;
  }

  String _formatSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _packs,
      builder: (context, _) {
        final state = _packs.state(OfflinePacksPage.tokyoPackId);
        final text = switch (state.status) {
          PackStatus.downloading => state.progress == null
              ? context.tr('pack_downloading')
              : '${(state.progress! * 100).round()}%',
          PackStatus.installed =>
            'v${state.metadata?.version ?? '1.0.0'} · '
                '${_formatSize(state.metadata?.sizeBytes ?? 0)}',
          PackStatus.failed => context.tr('pack_retry'),
          PackStatus.idle => context.tr('s_pack_val'),
        };

        return Text(
          text,
          textAlign: TextAlign.end,
          style: WType.body.copyWith(color: scheme.outline),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}
