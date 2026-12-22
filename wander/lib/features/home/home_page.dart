import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/tokens.dart';
import '../city/city_detail_page.dart';
import '../../ui/w_bottom_nav.dart';

part 'widgets/home_widgets.dart';

/// P2 · 首页
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P2:START --> 段。
/// 颜色取 Theme.of(context).colorScheme；尺寸/间距/圆角/字级取 tokens.dart。
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const route = '/p2';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        automaticallyImplyLeading: false,
        title: Text(context.tr('explore')),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          WSize.pagePadding, 0, WSize.pagePadding, WSpace.x5,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SearchBar(),
            const SizedBox(height: WSpace.x4),
            _MyCityCard(onTap: () => _toCity(context)),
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
              children: [
                Expanded(
                  child: _CityPackCard(
                    city: context.tr('city_kyoto'),
                    lang: context.tr('lang_jp'),
                    onTap: () => _toCity(context),
                  ),
                ),
                const SizedBox(width: WSpace.x3),
                Expanded(
                  child: _CityPackCard(
                    city: context.tr('city_paris'),
                    lang: context.tr('lang_fr'),
                    onTap: () => _toCity(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: WSpace.x3),
            _AddCityCard(label: context.tr('add_city')),
          ],
        ),
      ),
      bottomNavigationBar: const WBottomNav(currentIndex: 0),
    );
  }

  void _toCity(BuildContext context) =>
      Navigator.of(context).pushNamed(CityDetailPage.route);
}
