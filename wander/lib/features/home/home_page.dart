import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/data/network.dart';
import '../../core/i18n.dart';
import '../../core/tokens.dart';
import '../../core/travel_catalog.dart';
import '../../core/travel_images.dart';
import '../../ui/travel_image.dart';
import '../city/city_detail_page.dart';
import '../../ui/w_bottom_nav.dart';

part 'widgets/home_widgets.dart';

/// P2 · 首页
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P2:START --> 段。
/// 颜色取 Theme.of(context).colorScheme；尺寸/间距/圆角/字级取 tokens.dart。
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static const route = '/p2';

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _weatherRequested = false;
  String? _weatherText;

  /// 首页可搜索的城市条目。名称与副标题会用三种语言分别建立索引，
  /// 因此即使当前界面是中文，输入 Tokyo / Paris 也能命中。
  static const List<CityEntry> _entries = CityCatalog.entries;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_weatherRequested) {
      _weatherRequested = true;
      _loadWeather();
    }
  }

  Future<void> _loadWeather() async {
    try {
      final weather = await ServicesScope.of(context).weather.currentTokyo();
      if (!mounted) return;
      setState(() {
        _weatherText = '${weather.temperatureC.round()}°C';
      });
    } on Object {
      // 网络失败时保留原型中的本地天气文案。
    }
  }

  String _displayWeather(BuildContext context) =>
      _weatherText ?? context.tr('weather');

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {});
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
  }

  void _toCity(BuildContext context, String cityKey) {
    Navigator.of(context).pushNamed(
      CityDetailPage.route,
      arguments: CityDetailArguments(cityKey: cityKey),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final query = _searchController.text.trim();
    final isSearching = query.isNotEmpty;
    final results = isSearching
        ? _entries.where((entry) => entry.matches(query)).toList()
        : const <CityEntry>[];

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        automaticallyImplyLeading: false,
        title: Text(context.tr('explore')),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _searchFocusNode.requestFocus(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          WSize.pagePadding,
          0,
          WSize.pagePadding,
          WSpace.x5,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SearchBar(
              controller: _searchController,
              focusNode: _searchFocusNode,
              onChanged: _onSearchChanged,
              onClear: _clearSearch,
            ),
            const SizedBox(height: WSpace.x4),
            if (!isSearching) ...[
              _MyCityCard(
                label: context.tr('my_city'),
                weather: _displayWeather(context),
                offline: context.tr('offline_42mb'),
                imagePath: TravelImages.cityForNameKey('my_city'),
                onTap: () => _toCity(context, CityDetailPage.defaultCityKey),
              ),
              const SizedBox(height: WSpace.x5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      context.tr('city_packs'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: WType.title.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: WSpace.x2),
                  Text(
                    context.tr('pack_more'),
                    maxLines: 1,
                    style: WType.caption.copyWith(color: scheme.outline),
                  ),
                ],
              ),
              const SizedBox(height: WSpace.x3),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _CityPackCard(
                      city: context.tr('city_kyoto'),
                      lang: context.tr('lang_jp'),
                      imagePath: TravelImages.cityForNameKey('city_kyoto'),
                      onTap: () => _toCity(context, 'city_kyoto'),
                    ),
                  ),
                  const SizedBox(width: WSpace.x3),
                  Expanded(
                    child: _CityPackCard(
                      city: context.tr('city_paris'),
                      lang: context.tr('lang_fr'),
                      imagePath: TravelImages.cityForNameKey('city_paris'),
                      onTap: () => _toCity(context, 'city_paris'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: WSpace.x3),
              _AddCityCard(label: context.tr('add_city')),
            ] else if (results.isEmpty)
              _SearchEmpty(onClear: _clearSearch)
            else
              for (var i = 0; i < results.length; i++) ...[
                if (i > 0) const SizedBox(height: WSpace.x3),
                if (results[i].isMyCity)
                  _MyCityCard(
                    label: context.tr(results[i].nameKey),
                    weather: _displayWeather(context),
                    offline: results[i].offlineKey == null
                        ? ''
                        : context.tr(results[i].offlineKey!),
                    imagePath:
                        TravelImages.cityForNameKey(results[i].nameKey),
                    onTap: () => _toCity(context, results[i].routeKey),
                  )
                else
                  _CityPackCard(
                    city: context.tr(results[i].nameKey),
                    lang: results[i].subtitleKey == null
                        ? ''
                        : context.tr(results[i].subtitleKey!),
                    imagePath:
                        TravelImages.cityForNameKey(results[i].nameKey),
                    onTap: () => _toCity(context, results[i].routeKey),
                  ),
              ],
          ],
        ),
      ),
      bottomNavigationBar: const WBottomNav(currentIndex: 0),
    );
  }
}

/// 首页可搜索条目。匹配范围覆盖三语名称与副标题，
/// 避免当前界面语言导致英文关键词搜不到中文城市。
extension CityEntryMatch on CityEntry {
  bool matches(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return true;

    for (final lang in AppStrings.supported) {
      final name = AppStrings.of(lang, nameKey).toLowerCase();
      if (name.contains(query)) return true;

      final subtitle = subtitleKey == null
          ? ''
          : AppStrings.of(lang, subtitleKey!).toLowerCase();
      if (subtitle.contains(query)) return true;

      final offline = offlineKey == null
          ? ''
          : AppStrings.of(lang, offlineKey!).toLowerCase();
      if (offline.contains(query)) return true;
    }
    return false;
  }
}
