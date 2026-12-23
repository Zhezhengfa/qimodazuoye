import 'package:flutter/material.dart';

import 'core/app_state.dart';
import 'core/favorites.dart';
import 'core/theme.dart';
import 'ui/w_device_frame.dart';
import 'features/city/city_detail_page.dart';
import 'features/currency/currency_page.dart';
import 'features/dev/dev_index_page.dart';
import 'features/home/home_page.dart';
import 'features/map/map_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/phrase/phrase_card_page.dart';
import 'features/profile/profile_page.dart';
import 'features/settings/settings_page.dart';
import 'features/spot/spot_detail_page.dart';
import 'features/timezone/timezone_page.dart';
import 'features/tools/tools_page.dart';
import 'features/translate/translate_page.dart';

class WanderApp extends StatefulWidget {
  const WanderApp({super.key});

  @override
  State<WanderApp> createState() => _WanderAppState();
}

class _WanderAppState extends State<WanderApp> {
  AppSettings _settings = const AppSettings();
  final FavoritesModel _favorites = FavoritesModel();

  @override
  void initState() {
    super.initState();
    _favorites.load();
  }

  @override
  void dispose() {
    _favorites.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FavoritesScope(
      model: _favorites,
      child: WScope(
        settings: _settings,
        setLang: (lang) =>
            setState(() => _settings = _settings.copyWith(lang: lang)),
        setTheme: (mode) =>
            setState(() => _settings = _settings.copyWith(themeMode: mode)),
        child: MaterialApp(
          title: 'Wander',
          debugShowCheckedModeBanner: false,
          theme: WTheme.light(),
          darkTheme: WTheme.dark(),
          themeMode: _settings.themeMode,
          builder: (context, child) =>
              WDeviceFrame(child: child ?? const SizedBox.shrink()),
          initialRoute: DevIndexPage.route,
          routes: {
            DevIndexPage.route: (_) => const DevIndexPage(),
            OnboardingPage.route: (_) => const OnboardingPage(),
            HomePage.route: (_) => const HomePage(),
            CityDetailPage.route: (_) => const CityDetailPage(),
            MapPage.route: (_) => const MapPage(),
            SpotDetailPage.route: (_) => const SpotDetailPage(),
            PhraseCardPage.route: (_) => const PhraseCardPage(),
            ToolsPage.route: (_) => const ToolsPage(),
            CurrencyPage.route: (_) => const CurrencyPage(),
            TimezonePage.route: (_) => const TimezonePage(),
            TranslatePage.route: (_) => const TranslatePage(),
            ProfilePage.route: (_) => const ProfilePage(),
            SettingsPage.route: (_) => const SettingsPage(),
          },
        ),
      ),
    );
  }
}
