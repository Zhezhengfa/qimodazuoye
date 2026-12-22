import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/tokens.dart';
import '../../ui/w_bottom_nav.dart';
import '../currency/currency_page.dart';
import '../timezone/timezone_page.dart';
import '../translate/translate_page.dart';

/// p7 · 工具中心
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P7:START --> 段。
class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});

  static const route = '/p7';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(context.tr('p7_title')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: WSpace.x4),
            child: TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                foregroundColor: scheme.onSurface,
                padding: const EdgeInsets.symmetric(horizontal: WSpace.x3),
                shape: const StadiumBorder(),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      context.tr('city_name'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(Icons.expand_more,
                      size: WSpace.x5, color: scheme.onSurface),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
            WSize.pagePadding, WSpace.x2, WSize.pagePadding, WSpace.x5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: WSpace.x3,
              mainAxisSpacing: WSpace.x3,
              children: [
                _ToolCard(
                  icon: Icons.swap_horiz,
                  title: context.tr('tool1'),
                  subtitle: context.tr('tool1_sub'),
                  onTap: () =>
                      Navigator.of(context).pushNamed(CurrencyPage.route),
                ),
                _ToolCard(
                  icon: Icons.schedule,
                  title: context.tr('tool2'),
                  subtitle: context.tr('tool2_sub'),
                  onTap: () =>
                      Navigator.of(context).pushNamed(TimezonePage.route),
                ),
                _ToolCard(
                  icon: Icons.translate,
                  title: context.tr('tool3'),
                  subtitle: context.tr('tool3_sub'),
                  onTap: () =>
                      Navigator.of(context).pushNamed(TranslatePage.route),
                ),
                _ToolCard(
                  icon: Icons.straighten,
                  title: context.tr('tool4'),
                  subtitle: context.tr('tool4_sub'),
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: WSpace.x5),
            Text(
              context.tr('recent'),
              style: WType.title.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: WSpace.x3),
            Row(
              children: [
                Flexible(child: _RecentChip(text: context.tr('rec1'))),
                const SizedBox(width: WSpace.x2),
                Flexible(child: _RecentChip(text: context.tr('rec2'))),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: const WBottomNav(currentIndex: 2),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(WRadius.r3),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(WSpace.x4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: WSpace.x5, color: scheme.outline),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: WType.title.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: WSpace.x1),
                  Text(
                    subtitle,
                    style: WType.caption.copyWith(color: scheme.outline),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentChip extends StatelessWidget {
  const _RecentChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: WSpace.x3, vertical: WSpace.x1),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(WRadius.pill),
      ),
      child: Text(
        text,
        style: WType.caption.copyWith(color: scheme.onSurface),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
