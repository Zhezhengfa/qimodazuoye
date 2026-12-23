import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_state.dart';
import 'core/data/network.dart';
import 'core/favorites.dart';
import 'core/phrase_favorites.dart';
import 'core/theme.dart';
import 'core/timezone_cities.dart';
import 'core/trips.dart';
import 'core/translation_favorites.dart';
import 'ui/w_device_frame.dart';
import 'features/city/city_detail_page.dart';
import 'features/currency/currency_page.dart';
import 'features/home/home_page.dart';
import 'features/map/map_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/packs/offline_packs_page.dart';
import 'features/phrase/phrase_card_page.dart';
import 'features/profile/profile_page.dart';
import 'features/saved/saved_places_page.dart';
import 'features/settings/settings_page.dart';
import 'features/settings/legal_pages.dart';
import 'features/spot/spot_detail_page.dart';
import 'features/timezone/timezone_page.dart';
import 'features/tools/tools_page.dart';
import 'features/translate/translate_page.dart';
import 'features/translate/translation_favorites_page.dart';
import 'features/trip/trip_page.dart';

class WanderApp extends StatefulWidget {
  const WanderApp({super.key});

  @override
  State<WanderApp> createState() => _WanderAppState();
}

class _WanderAppState extends State<WanderApp> {
  final AppSettingsModel _settings = AppSettingsModel();
  final FavoritesModel _favorites = FavoritesModel();
  final TripModel _trips = TripModel();
  final TranslationFavoritesModel _translationFavorites =
      TranslationFavoritesModel();
  final TimezoneCitiesModel _timezoneCities = TimezoneCitiesModel();
  final PhraseFavoritesModel _phraseFavorites = PhraseFavoritesModel();
  late final Future<AppServices> _servicesFuture;

  @override
  void initState() {
    super.initState();
    _settings.addListener(_handleSettingsChanged);
    _servicesFuture = AppServices.create();
    _settings.load();
    _favorites.load();
    _trips.load();
    _translationFavorites.load();
    _timezoneCities.load();
    _phraseFavorites.load();
  }

  void _handleSettingsChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _settings.removeListener(_handleSettingsChanged);
    _settings.dispose();
    _favorites.dispose();
    _trips.dispose();
    _translationFavorites.dispose();
    _timezoneCities.dispose();
    _phraseFavorites.dispose();
    _servicesFuture.then((services) => services.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppServices>(
      future: _servicesFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Directionality(
            textDirection: TextDirection.ltr,
            child: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }

        return ServicesScope(
          services: snapshot.data!,
          child: TripScope(
            model: _trips,
            child: TranslationFavoritesScope(
              model: _translationFavorites,
              child: FavoritesScope(
                model: _favorites,
                child: TimezoneCitiesScope(
                  model: _timezoneCities,
                  child: PhraseFavoritesScope(
                    model: _phraseFavorites,
                    child: WScope(
                      model: _settings,
                      child: MaterialApp(
                        title: 'Wander',
                        debugShowCheckedModeBanner: false,
                        locale: Locale(_settings.lang),
                        localizationsDelegates: const [
                          GlobalMaterialLocalizations.delegate,
                          GlobalWidgetsLocalizations.delegate,
                          GlobalCupertinoLocalizations.delegate,
                        ],
                        supportedLocales: const [
                          Locale('zh'),
                          Locale('en'),
                          Locale('ko'),
                        ],
                        theme: WTheme.light(),
                        darkTheme: WTheme.dark(),
                        themeMode: _settings.themeMode,
                        builder: (context, child) => WDeviceFrame(
                          child: child ?? const SizedBox.shrink(),
                        ),
                        initialRoute: OnboardingPage.route,
                        onGenerateRoute: (settings) {
                          if (settings.name != SpotDetailPage.route)
                            return null;
                          final arguments = settings.arguments;
                          return MaterialPageRoute<void>(
                            settings: settings,
                            builder: (_) => SpotDetailPage(
                              spotId: arguments is SpotDetailArguments
                                  ? arguments.spotId
                                  : SpotDetailPage.defaultSpotId,
                              titleKey: arguments is SpotDetailArguments
                                  ? arguments.titleKey
                                  : 'spot1',
                              localKey: arguments is SpotDetailArguments
                                  ? arguments.localKey
                                  : 'p5_local',
                              romaKey: arguments is SpotDetailArguments
                                  ? arguments.romaKey
                                  : 'p5_roma',
                              tagKey: arguments is SpotDetailArguments
                                  ? arguments.tagKey
                                  : 'tag_must',
                              categoryKey: arguments is SpotDetailArguments
                                  ? arguments.categoryKey
                                  : 'spot1_cat',
                              hoursKey: arguments is SpotDetailArguments
                                  ? arguments.hoursKey
                                  : 'spot1_hours',
                              addressKey: arguments is SpotDetailArguments
                                  ? arguments.addressKey
                                  : 'p5_addr',
                              descriptionKeys: arguments is SpotDetailArguments
                                  ? arguments.descriptionKeys
                                  : const ['p5_desc1', 'p5_desc2', 'p5_desc3'],
                              latitude: arguments is SpotDetailArguments
                                  ? arguments.latitude
                                  : null,
                              longitude: arguments is SpotDetailArguments
                                  ? arguments.longitude
                                  : null,
                              imagePath: arguments is SpotDetailArguments
                                  ? arguments.imagePath
                                  : null,
                              imageUrl: arguments is SpotDetailArguments
                                  ? arguments.imageUrl
                                  : null,
                            ),
                          );
                        },
                        routes: {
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
                          FavoritesPage.route: (_) => const FavoritesPage(),
                          TripPage.route: (_) => const TripPage(),
                          TranslationFavoritesPage.route: (_) =>
                              const TranslationFavoritesPage(),
                          SettingsPage.route: (_) => const SettingsPage(),
                          TermsPage.route: (_) => const TermsPage(),
                          PrivacyPage.route: (_) => const PrivacyPage(),
                          OfflinePacksPage.route: (_) =>
                              const OfflinePacksPage(),
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
