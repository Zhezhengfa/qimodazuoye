import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/tokens.dart';
import '../../core/travel_images.dart';
import '../../ui/travel_image.dart';
import '../home/home_page.dart';

/// P1 · 引导页
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P1:START --> 段。
/// 颜色取 Theme.of(context).colorScheme；尺寸/间距/圆角/字级取 tokens.dart。
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  static const route = '/p1';

  /// 插画占位高度（屏内常量，与 P3 头图 160 / P5 大图 180 同类，非通用令牌）。
  static const double _imageHeight = 300;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final scope = WScope.of(context);
    final lang = scope.lang;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    WSize.pagePadding,
                    0,
                    WSize.pagePadding,
                    WSpace.x6,
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: WSize.button,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            _Chip(
                              label: context.tr('skip'),
                              onTap: () => _toHome(context),
                            ),
                          ],
                        ),
                      ),
                      _ImagePlaceholder(
                        height: _imageHeight,
                        label: context.tr('img'),
                        imagePath: TravelImages.cityTokyo,
                      ),
                      const SizedBox(height: WSpace.x6),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr('onb_title1'), style: WType.h2),
                          const SizedBox(height: WSpace.x1),
                          Text(context.tr('onb_title2'), style: WType.h2),
                          const SizedBox(height: WSpace.x3),
                          Text(
                            context.tr('onb_desc1'),
                            style: WType.body.copyWith(color: scheme.outline),
                          ),
                          Text(
                            context.tr('onb_desc2'),
                            style: WType.body.copyWith(color: scheme.outline),
                          ),
                        ],
                      ),
                      const SizedBox(height: WSpace.x5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _Dot(active: true, width: WSpace.x5),
                          const SizedBox(width: WSpace.x2),
                          _Dot(active: false, width: WSpace.x2),
                          const SizedBox(width: WSpace.x2),
                          _Dot(active: false, width: WSpace.x2),
                        ],
                      ),
                      const SizedBox(height: WSpace.x5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _Chip(
                            label: context.tr('lang_zh'),
                            active: lang == 'zh',
                            onTap: () => scope.setLang('zh'),
                          ),
                          const SizedBox(width: WSpace.x2),
                          _Chip(
                            label: context.tr('lang_en'),
                            active: lang == 'en',
                            onTap: () => scope.setLang('en'),
                          ),
                        ],
                      ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => _toHome(context),
                          child: Text(context.tr('start')),
                        ),
                      ),
                      const SizedBox(height: WSpace.x3),
                      Text(
                        context.tr('no_login'),
                        textAlign: TextAlign.center,
                        style: WType.caption.copyWith(color: scheme.outline),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _toHome(BuildContext context) =>
      Navigator.of(context).pushNamed(HomePage.route);
}

/// 图片占位：surfaceVariant 底 + 圆角 12 + 居中「图片」，与原型 .img 一致。
class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({
    required this.height,
    required this.label,
    this.imagePath,
  });

  final double height;
  final String label;
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: imagePath == null
          ? Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(WRadius.r3),
              ),
              child: Text(
                label,
                style: WType.caption.copyWith(color: scheme.outline),
              ),
            )
          : TravelImage(
              assetPath: imagePath,
              radius: WRadius.r3,
            ),
    );
  }
}

/// 标签 chip：高 24、全圆角、1px outline；选中态主色实心。
class _Chip extends StatelessWidget {
  const _Chip({required this.label, this.active = false, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: WSize.chip,
        padding: const EdgeInsets.symmetric(horizontal: WSpace.x3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? scheme.primary : scheme.surface,
          borderRadius: BorderRadius.circular(WRadius.pill),
          border: Border.all(color: active ? scheme.primary : scheme.outline),
        ),
        child: Text(
          label,
          style: WType.caption.copyWith(
            color: active ? scheme.onPrimary : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

/// 页码指示点：高 4；激活 24 宽主色，未激活 8 宽 outline。
class _Dot extends StatelessWidget {
  const _Dot({required this.active, required this.width});

  final bool active;
  final double width;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: WSpace.x1,
      decoration: BoxDecoration(
        color: active ? scheme.primary : scheme.outline,
        borderRadius: BorderRadius.circular(WRadius.pill),
      ),
    );
  }
}
