part of '../home_page.dart';

/// 搜索框：高 56，surfaceVariant 底 + 圆角 12（照抄原型 .card 半径）。
class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: WSize.field,
      padding: const EdgeInsets.symmetric(horizontal: WSpace.x4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(WRadius.r3),
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: 20, color: scheme.outline),
          const SizedBox(width: WSpace.x2),
          Expanded(
            child: Text(
              context.tr('search_hint'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: WType.body.copyWith(color: scheme.outline),
            ),
          ),
        ],
      ),
    );
  }
}

/// 我的城市卡：高 96，surfaceVariant 底 + 描边，右上角离线 chip，点进 /p3。
class _MyCityCard extends StatelessWidget {
  const _MyCityCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: WSize.card,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(WRadius.r3),
          border: Border.all(color: scheme.outline),
        ),
        child: Stack(
          children: [
            Positioned(
              top: WSpace.x3,
              right: WSpace.x3,
              child: _MiniChip(label: context.tr('offline_42mb')),
            ),
            Positioned(
              left: WSpace.x4,
              bottom: WSpace.x6 + WSpace.x2,
              child: Text(context.tr('my_city'), style: WType.h2),
            ),
            Positioned(
              left: WSpace.x4,
              right: WSpace.x4,
              bottom: WSpace.x3,
              child: Text(context.tr('weather'),
                  style: WType.caption.copyWith(color: scheme.outline)),
            ),
          ],
        ),
      ),
    );
  }
}

/// 小标签：高 24、全圆角、surface 底 + outline 描边。
class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: WSize.chip,
      padding: const EdgeInsets.symmetric(horizontal: WSpace.x3),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(WRadius.pill),
        border: Border.all(color: scheme.outline),
      ),
      child: Text(label,
          style: WType.caption.copyWith(color: scheme.onSurface)),
    );
  }
}

/// 城市包卡片：72 高图位 + 名称/语言，点进 /p3。
class _CityPackCard extends StatelessWidget {
  const _CityPackCard({
    required this.city,
    required this.lang,
    required this.onTap,
  });

  final String city;
  final String lang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(WRadius.r3),
          border: Border.all(color: scheme.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: WSize.listItem,
              alignment: Alignment.center,
              color: scheme.surfaceContainerHighest,
              child: Text(context.tr('img'),
                  style: WType.caption.copyWith(color: scheme.outline)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WSpace.x3, WSpace.x2, WSpace.x3, WSpace.x2,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(city,
                      style: WType.title.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: WSpace.x1),
                  Text(lang,
                      style: WType.caption.copyWith(color: scheme.outline)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 虚线「＋城市」卡：跨整行、高 64。
class _AddCityCard extends StatelessWidget {
  const _AddCityCard({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () {},
      child: CustomPaint(
        painter: _DashedRectPainter(
          color: scheme.outline,
          radius: WRadius.r3,
        ),
        child: Container(
          height: WSize.cardSmall,
          alignment: Alignment.center,
          child: Text(label,
              style: WType.caption.copyWith(color: scheme.outline)),
        ),
      ),
    );
  }
}

/// 无第三方库的圆角虚线描边（原型 border-style:dashed）。
class _DashedRectPainter extends CustomPainter {
  _DashedRectPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(radius),
      ));
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      const dash = 6.0, gap = 4.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter old) => old.color != color;
}
