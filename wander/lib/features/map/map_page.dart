import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/tokens.dart';

/// p4 · 地图（离线手绘图 + 点位 + 底部点位抽屉）
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P4:START --> 段。
class MapPage extends StatelessWidget {
  const MapPage({super.key});

  static const route = '/p4';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(context.tr('map_title')),
      ),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _GridPainter(color: scheme.outline),
              ),
            ),
            const _MapShapes(),
            const Positioned(top: WSpace.x3, left: WSpace.x3, child: _OfflineChip()),
            const Positioned(
              right: WSpace.x3,
              bottom: WSpace.x6 * 7,
              child: _ZoomControls(),
            ),
            Positioned.fill(
              child: DraggableScrollableSheet(
                initialChildSize: 0.3,
                minChildSize: 0.3,
                maxChildSize: 0.7,
                builder: (context, controller) =>
                    _SpotDrawer(scrollController: controller),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double x = 0; x <= size.width; x += WSpace.x6) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += WSpace.x6) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.color != color;
}

class _MapShapes extends StatelessWidget {
  const _MapShapes();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        return Stack(
          children: [
            Positioned(
              left: w * 0.12,
              top: h * 0.16,
              width: w * 0.24,
              height: h * 0.17,
              child: Transform.rotate(
                angle: -0.07,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    border: Border.all(color: scheme.outline),
                  ),
                ),
              ),
            ),
            Positioned(
              right: w * 0.18,
              top: h * 0.28,
              width: WSpace.x6 * 2,
              height: WSpace.x6 * 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.outline),
                ),
              ),
            ),
            _pin(scheme, left: w * 0.28, top: h * 0.38, size: WSpace.x4 + 2),
            _pin(scheme, left: w * 0.62, top: h * 0.30, size: WSpace.x4),
            _pin(scheme, left: w * 0.46, top: h * 0.58, size: WSpace.x4),
            _pin(scheme, right: w * 0.24, top: h * 0.52, size: WSpace.x4),
          ],
        );
      },
    );
  }

  Widget _pin(ColorScheme scheme,
      {double? left, double? right, required double top, required double size}) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: scheme.primary,
          shape: BoxShape.circle,
          border: Border.all(color: scheme.onPrimary, width: 2),
        ),
      ),
    );
  }
}

class _OfflineChip extends StatelessWidget {
  const _OfflineChip();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: WSpace.x3, vertical: WSpace.x1),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border.all(color: scheme.outline),
        borderRadius: BorderRadius.circular(WRadius.pill),
      ),
      child: Text(
        context.tr('offline_map'),
        style: WType.caption.copyWith(color: scheme.onSurface),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _ZoomControls extends StatelessWidget {
  const _ZoomControls();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget button(String label) => Container(
          width: WSize.button,
          height: WSize.button,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border.all(color: scheme.outline),
            borderRadius: BorderRadius.circular(WRadius.r3),
          ),
          child: Text(label, style: WType.title.copyWith(color: scheme.onSurface)),
        );
    return Column(
      children: [
        button('+'),
        const SizedBox(height: WSpace.x1),
        button('−'),
      ],
    );
  }
}

class _SpotDrawer extends StatelessWidget {
  const _SpotDrawer({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outline)),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(WRadius.r4),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(
            WSize.pagePadding, WSpace.x3, WSize.pagePadding, WSpace.x6),
        children: [
          Center(
            child: Container(
              width: WSpace.x6,
              height: WSpace.x1,
              decoration: BoxDecoration(
                color: scheme.outline,
                borderRadius: BorderRadius.circular(WRadius.pill),
              ),
            ),
          ),
          const SizedBox(height: WSpace.x3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: WSize.tab,
                height: WSize.tab,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(WRadius.r2),
                ),
                child: Text(
                  context.tr('img'),
                  style: WType.caption.copyWith(color: scheme.onSurface),
                ),
              ),
              const SizedBox(width: WSpace.x3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('drawer_spot'),
                      style: WType.title.copyWith(color: scheme.onSurface),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: WSpace.x2),
                    Row(
                      children: [
                        Flexible(child: _Chip(text: context.tr('walk'))),
                        const SizedBox(width: WSpace.x2),
                        Flexible(child: _Chip(text: context.tr('tag_free'))),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: WSpace.x3),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  child: Text(
                    context.tr('fav'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: WSpace.x2),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pushNamed('/p5'),
                  child: Text(
                    context.tr('nav'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: WSpace.x2, vertical: WSpace.x1),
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
