import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/data/network.dart';
import '../../core/data/packs.dart';
import '../../core/tokens.dart';
import '../map/map_page.dart';
import '../packs/offline_packs_page.dart';
import '../phrase/phrase_card_page.dart';
import '../spot/spot_detail_page.dart';
import '../tools/tools_page.dart';
import '../../ui/w_bottom_nav.dart';

part 'widgets/city_widgets.dart';

/// P3 · 城市详情
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P3:START --> 段。
/// 颜色取 Theme.of(context).colorScheme；尺寸/间距/圆角/字级取 tokens.dart。
class CityDetailPage extends StatelessWidget {
  const CityDetailPage({super.key});

  static const route = '/p3';

  /// 头图展开高度（屏内常量，与 P1 插画 300 同类，非通用令牌）。
  static const double _heroHeight = 160;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tr = context.tr;
    return Scaffold(
      backgroundColor: scheme.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: _heroHeight,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            backgroundColor: scheme.surface,
            leading: _CircleIconButton(
              icon: Icons.arrow_back,
              onTap: () => Navigator.of(context).maybePop(),
            ),
            actions: [
              _CircleIconButton(
                icon: Icons.star_border,
                color: scheme.primary,
                onTap: () {},
              ),
              const SizedBox(width: WSpace.x2),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: _HeroImage(
                name: tr('city_name'),
                roma: tr('city_roma'),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              WSize.pagePadding, 0, WSize.pagePadding, WSpace.x5,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: WSpace.x4),
                const _InfoChipsRow(),
                const SizedBox(height: WSpace.x4),
                _QuickActionsRow(
                  onMap: () => _to(context, MapPage.route),
                  onPhrase: () => _to(context, PhraseCardPage.route),
                  onTools: () => _to(context, ToolsPage.route),
                ),
                const SizedBox(height: WSpace.x4),
                const _CategoryTabs(),
                _SpotTile(
                  title: tr('spot1'),
                  hours: tr('spot1_hours'),
                  cat: tr('spot1_cat'),
                  tag: tr('tag_free'),
                  divided: true,
                  onTap: () => _to(context, SpotDetailPage.route),
                ),
                _SpotTile(
                  title: tr('spot2'),
                  hours: tr('spot2_hours'),
                  cat: tr('spot2_cat'),
                  tag: tr('tag_must'),
                  divided: true,
                  onTap: () => _to(context, SpotDetailPage.route),
                ),
                _SpotTile(
                  title: tr('spot3'),
                  hours: tr('spot3_hours'),
                  cat: tr('spot3_cat'),
                  tag: tr('tag_must'),
                  divided: false,
                  onTap: () => _to(context, SpotDetailPage.route),
                ),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const WBottomNav(currentIndex: 1),
    );
  }

  void _to(BuildContext context, String route) =>
      Navigator.of(context).pushNamed(route);
}
