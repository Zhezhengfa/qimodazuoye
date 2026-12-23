import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/favorites.dart';
import '../../core/tokens.dart';
import '../../core/travel_catalog.dart';
import '../../core/trips.dart';
import '../../core/translation_favorites.dart';
import '../../ui/w_bottom_nav.dart';
import '../saved/saved_places_page.dart';
import '../trip/trip_page.dart';
import '../settings/settings_page.dart';
import '../translate/translation_favorites_page.dart';

/// p11 · 我的
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P11:START --> 段。
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const route = '/p11';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final favorites = FavoritesScope.of(context);
    final trips = TripScope.of(context);
    final translations = TranslationFavoritesScope.of(context);
    final settings = WScope.of(context);
    final themeMode = settings.themeMode;
    final stats = <List<String>>[
      [CityCatalog.count.toString(), 'stat_cities'],
      [favorites.count.toString(), 'stat_fav'],
      [PhraseCatalog.count.toString(), 'stat_phrase'],
      [trips.count.toString(), 'stat_trip'],
    ];
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(context.tr('me')),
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
            Card(
              child: Padding(
                padding: const EdgeInsets.all(WSpace.x4),
                child: Row(
                  children: [
                    Container(
                      width: WSpace.x6 * 2,
                      height: WSpace.x6 * 2,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person_outline,
                        size: WSpace.x6,
                        color: scheme.outline,
                      ),
                    ),
                    const SizedBox(width: WSpace.x4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('p11_name'),
                            style: WType.h2.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: WSpace.x1),
                          Text(
                            context.tr('profile_sub'),
                            style: WType.caption.copyWith(
                              color: scheme.outline,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: WSpace.x4),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: WSpace.x4),
                child: Row(
                  children: [
                    for (var i = 0; i < stats.length; i++) ...[
                      if (i > 0)
                        Container(
                          width: 1,
                          height: WSpace.x6,
                          color: scheme.outline,
                        ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              stats[i][0],
                              style: WType.h2.copyWith(
                                color: scheme.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: WSpace.x1),
                            Text(
                              context.tr(stats[i][1]),
                              style: WType.caption.copyWith(
                                color: scheme.outline,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: WSpace.x4),
            Row(
              children: [
                Expanded(
                  child: _ThemeButton(
                    text: context.tr('theme_light'),
                    selected: themeMode == ThemeMode.light,
                    onTap: () => settings.setTheme(ThemeMode.light),
                  ),
                ),
                const SizedBox(width: WSpace.x2),
                Expanded(
                  child: _ThemeButton(
                    text: context.tr('theme_dark'),
                    selected: themeMode == ThemeMode.dark,
                    onTap: () => settings.setTheme(ThemeMode.dark),
                  ),
                ),
                const SizedBox(width: WSpace.x2),
                Expanded(
                  child: _ThemeButton(
                    text: context.tr('s_theme_val'),
                    selected: themeMode == ThemeMode.system,
                    onTap: () => settings.setTheme(ThemeMode.system),
                  ),
                ),
              ],
            ),
            const SizedBox(height: WSpace.x4),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _MenuRow(
                    icon: Icons.route_outlined,
                    title: context.tr('my_trip'),
                    trailingText: trips.count.toString(),
                    divider: true,
                    onTap: () =>
                        Navigator.of(context).pushNamed(TripPage.route),
                  ),
                  _MenuRow(
                    icon: Icons.star_border,
                    title: context.tr('my_fav'),
                    trailingText: favorites.count.toString(),
                    divider: true,
                    onTap: () =>
                        Navigator.of(context).pushNamed(FavoritesPage.route),
                  ),
                  _MenuRow(
                    icon: Icons.translate_outlined,
                    title: context.tr('translation_fav_title'),
                    trailingText: translations.count.toString(),
                    divider: true,
                    onTap: () =>
                        Navigator.of(context)
                            .pushNamed(TranslationFavoritesPage.route),
                  ),
                  _MenuRow(
                    icon: Icons.cloud_download_outlined,
                    title: context.tr('offline_packs'),
                    divider: true,
                    onTap: () =>
                        Navigator.of(context).pushNamed(SettingsPage.route),
                  ),
                  _MenuRow(
                    icon: Icons.settings_outlined,
                    title: context.tr('settings'),
                    divider: false,
                    onTap: () =>
                        Navigator.of(context).pushNamed(SettingsPage.route),
                  ),
                ],
              ),
            ),
            const SizedBox(height: WSpace.x5),
            Center(
              child: Text(
                'v${context.tr('version_val')}',
                style: WType.caption.copyWith(color: scheme.outline),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const WBottomNav(currentIndex: 3),
    );
  }
}

class _ThemeButton extends StatelessWidget {
  const _ThemeButton({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primary : scheme.surfaceContainerHighest,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? scheme.primary : scheme.outline),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: WSize.button,
          child: Center(
            child: Text(
              text,
              style: WType.body.copyWith(
                color: selected ? scheme.onPrimary : scheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.divider,
    required this.onTap,
    this.trailingText,
  });

  final IconData icon;
  final String title;
  final bool divider;
  final VoidCallback onTap;
  final String? trailingText;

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
            Icon(icon, size: WSpace.x5, color: scheme.outline),
            const SizedBox(width: WSpace.x3),
            Expanded(
              child: Text(
                title,
                style: WType.body.copyWith(color: scheme.onSurface),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (trailingText != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: WSpace.x2,
                  vertical: WSpace.x1,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.primary),
                  borderRadius: BorderRadius.circular(WRadius.pill),
                ),
                child: Text(
                  trailingText!,
                  style: WType.caption.copyWith(color: scheme.primary),
                ),
              ),
              const SizedBox(width: WSpace.x2),
            ],
            Icon(Icons.chevron_right, size: WSpace.x5, color: scheme.outline),
          ],
        ),
      ),
    );
  }
}
