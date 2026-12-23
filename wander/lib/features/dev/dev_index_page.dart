import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/i18n.dart';
import '../../core/tokens.dart';
import '../city/city_detail_page.dart';
import '../currency/currency_page.dart';
import '../home/home_page.dart';
import '../map/map_page.dart';
import '../onboarding/onboarding_page.dart';
import '../packs/offline_packs_page.dart';
import '../phrase/phrase_card_page.dart';
import '../profile/profile_page.dart';
import '../saved/saved_places_page.dart';
import '../trip/trip_page.dart';
import '../settings/settings_page.dart';
import '../settings/legal_pages.dart';
import '../spot/spot_detail_page.dart';
import '../timezone/timezone_page.dart';
import '../tools/tools_page.dart';
import '../translate/translate_page.dart';
import '../translate/translation_favorites_page.dart';

/// 开发索页：骨架阶段用来一屏屏点检，交付前把 initialRoute 改回 OnboardingPage。
class DevIndexPage extends StatelessWidget {
  const DevIndexPage({super.key});

  static const route = '/index';

  static const List<(String, String)> _items = [
    (OnboardingPage.route, 'p1'),
    (HomePage.route, 'p2'),
    (CityDetailPage.route, 'p3'),
    (MapPage.route, 'p4'),
    (SpotDetailPage.route, 'p5'),
    (PhraseCardPage.route, 'p6'),
    (ToolsPage.route, 'p7'),
    (CurrencyPage.route, 'p8'),
    (TimezonePage.route, 'p9'),
    (TranslatePage.route, 'p10'),
    (TranslationFavoritesPage.route, 'translation_fav_title'),
    (ProfilePage.route, 'p11'),
    (SettingsPage.route, 'p12'),
    (TermsPage.route, 'a_terms'),
    (PrivacyPage.route, 'a_privacy'),
    (OfflinePacksPage.route, 'packs_title'),
    (TripPage.route, 'trip_title'),
    (FavoritesPage.route, 'favorites_title'),
  ];

  @override
  Widget build(BuildContext context) {
    final scope = WScope.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Wander · 开发索引')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: WSize.pagePadding),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: WSpace.x2,
                    runSpacing: WSpace.x1,
                    children: [
                      for (final code in AppStrings.supported)
                        ChoiceChip(
                          label: Text(AppStrings.labels[code] ?? code),
                          selected: scope.lang == code,
                          onSelected: (_) => scope.setLang(code),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => scope.setTheme(
                    scope.themeMode == ThemeMode.dark
                        ? ThemeMode.light
                        : ThemeMode.dark,
                  ),
                  icon: Icon(
                    scope.themeMode == ThemeMode.dark
                        ? Icons.light_mode
                        : Icons.dark_mode,
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView.separated(
              itemCount: _items.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, indent: WSize.pagePadding),
              itemBuilder: (context, i) {
                final (route, key) = _items[i];
                return ListTile(
                  title: Text(context.tr(key)),
                  subtitle: Text(route),
                  trailing: Icon(Icons.chevron_right, color: scheme.outline),
                  onTap: () => Navigator.of(context).pushNamed(route),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
